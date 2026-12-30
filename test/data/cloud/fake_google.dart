import 'dart:convert';
import 'dart:io';

import 'package:spendlight/data/backup/cloud/cloud_config.dart';

import 'fake_rules.dart';

/// A small stand-in for Google that keeps records in memory and can be told to
/// misbehave.
class FakeGoogle {
  FakeGoogle._(this._server) {
    _server.listen(_answer);
  }

  /// Uses the database at [firestore] instead of its own, and the tokens that
  /// one expects.
  String? firestore;
  String Function(String uid)? tokenFor;

  static Future<FakeGoogle> start() async =>
      FakeGoogle._(await HttpServer.bind(InternetAddress.loopbackIPv4, 0));

  final HttpServer _server;
  final Records records = {};
  final seen = <String>[];

  /// Somebody who was deleted is a new person the next time.
  final _people = <String, String>{};
  final _gone = <String>{};

  /// Accounts at Firebase, whether they have a backup or not.
  Iterable<String> get people => _people.values;

  /// Everything that was ever sent, to look for what must not be in there.
  final sent = StringBuffer();

  /// Writes the next commit but hangs up before answering.
  var losesNextAnswer = false;

  /// Hangs up before the next commits without writing them.
  var losesCommits = 0;

  /// Has a problem of its own right after a lost answer.
  var failsAfterLost = false;

  /// The status and name of an error for the next request to Firestore.
  (int, String)? nextError;
  var acceptsRefresh = true;
  var failsDelete = false;
  var failsCommit = false;
  var refreshes = 0;

  /// Hangs up before the next reads.
  var losesReads = 0;

  /// Whether the rules of the database know of PINs. Those of version 1.7.0 do
  /// not.
  var knowsPins = true;

  /// Whether a commit that comes too late is refused by the rules before anybody
  /// looks at what it was made for.
  var asksRulesFirst = false;

  /// Run once, between a read and the commit after it.
  void Function()? beforeCommit;

  /// Run once, after a commit was written.
  void Function()? afterCommit;

  /// When somebody signed in, for each token to renew that with. No two are the
  /// same.
  final _signedIn = <String, int>{};
  var _seconds = 1800000000;

  String _token(String uid, int signIn) {
    String part(Object value) =>
        base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
    return '${part({'alg': 'none'})}.'
        '${part({'sub': uid, 'auth_time': signIn, 'iat': ++_seconds})}.';
  }

  static Asker _askerOf(String token) {
    final claims = jsonDecode(
      utf8.decode(base64Url.decode(base64Url.normalize(token.split('.')[1]))),
    ) as Map<String, Object?>;
    return (
      uid: claims['sub']! as String,
      signIn: claims['auth_time']! as int,
      token: claims['iat']! as int,
    );
  }

  /// The clock of the server.
  DateTime now = DateTime.utc(2027, 4, 12, 9);
  var _version = 0;

  CloudConfig get config {
    final base = 'http://127.0.0.1:${_server.port}';
    return CloudConfig(
      projectId: 'demo',
      apiKey: 'key',
      webClientId: 'web',
      auth: base,
      token: base,
      firestore: firestore ?? base,
    );
  }

  Future<void> stop() => _server.close(force: true);

  static const _root = 'projects/demo/databases/(default)/documents/';

  /// Takes requests and never answers.
  var isStuck = false;

  Future<void> _answer(HttpRequest request) async {
    if (isStuck) return;
    final body = await utf8.decoder.bind(request).join();
    sent.writeln(body);
    final path = request.uri.path;
    seen.add(path.split('/').last);

    Future<void> reply(int status, Object value) async {
      request.response
        ..statusCode = status
        ..headers.contentType = ContentType.json
        ..write(jsonEncode(value));
      await request.response.close();
    }

    if (path.endsWith('accounts:signInWithIdp')) {
      final token = Uri.splitQueryString(
        (jsonDecode(body) as Map)['postBody'] as String,
      )['id_token']!;
      final uid = _people.putIfAbsent(
        token,
        () => '$token${'x' * _gone.length}',
      );
      final signIn = ++_seconds;
      final refresh = 'refresh-$uid-s$signIn';
      _signedIn[refresh] = signIn;
      return reply(200, {
        'localId': uid,
        'email': '$token@example.com',
        'idToken': tokenFor?.call(uid) ?? _token(uid, signIn),
        'refreshToken': refresh,
        'expiresIn': '3600',
      });
    }
    if (path.endsWith('accounts:delete')) {
      if (failsDelete) {
        failsDelete = false;
        return reply(503, {
          'error': {'status': 'UNAVAILABLE', 'message': 'x'},
        });
      }
      final token = (jsonDecode(body) as Map)['idToken'] as String;
      if (tokenFor == null) {
        removePerson(_askerOf(token).uid);
      }
      return reply(200, {});
    }
    if (path.endsWith('/token')) {
      final asked = Uri.splitQueryString(body)['refresh_token']!.split('-')[1];
      if (!acceptsRefresh || _gone.contains(asked)) {
        return reply(400, {
          'error': {'message': 'TOKEN_EXPIRED', 'status': 'INVALID_ARGUMENT'},
        });
      }
      refreshes++;
      final refresh = Uri.splitQueryString(body)['refresh_token']!;
      final uid = refresh.split('-')[1];
      final next = 'refresh-$uid-$refreshes';
      final signIn = _signedIn[next] = _signedIn[refresh] ?? ++_seconds;
      return reply(200, {
        'id_token': tokenFor?.call(uid) ?? _token(uid, signIn),
        'refresh_token': next,
        'expires_in': '3600',
      });
    }

    if (nextError case (final status, final name)) {
      nextError = null;
      return reply(status, {
        'error': {'status': name, 'message': 'x'},
      });
    }
    Future<void> refuse() => reply(403, {
      'error': {'status': 'PERMISSION_DENIED', 'message': 'x'},
    });
    final asker = _askerOf(
      request.headers.value('authorization')!.replaceFirst('Bearer ', ''),
    );
    final value = jsonDecode(body) as Map<String, Object?>;
    if (path.endsWith(':batchGet')) {
      final names = (value['documents']! as List).cast<String>();
      if (losesReads > 0) {
        losesReads--;
        final socket = await request.response.detachSocket(writeHeaders: false);
        socket.destroy();
        return;
      }
      final rules = FakeRules(records, records, now, asker);
      if (!names.every(rules.allowsRead) ||
          !knowsPins && names.any((name) => name.contains('/locks/'))) {
        return refuse();
      }
      final readTime = now.toIso8601String();
      return reply(200, [
        // Google does not promise any order.
        for (final name in names.reversed)
          if (records[name] case final record?)
            {
              'found': {
                'name': name,
                'fields': record.fields,
                'updateTime': record.version,
              },
              'readTime': readTime,
            }
          else
            {'missing': name, 'readTime': readTime},
      ]);
    }

    final change = beforeCommit;
    beforeCommit = null;
    change?.call();
    if (failsCommit) {
      failsCommit = false;
      return reply(503, {
        'error': {'status': 'UNAVAILABLE', 'message': 'x'},
      });
    }
    if (losesCommits > 0) {
      losesCommits--;
      final socket = await request.response.detachSocket(writeHeaders: false);
      socket.destroy();
      return;
    }
    final writes = (value['writes']! as List).cast<Map<String, Object?>>();
    String nameOf(Map<String, Object?> write) =>
        (write['delete'] ?? (write['update']! as Map)['name'])! as String;

    final Records next = {...records};
    for (final write in writes) {
      final name = nameOf(write);
      if (write.containsKey('delete')) {
        next.remove(name);
        continue;
      }
      final update = write['update']! as Map<String, Object?>;
      next[name] = (
        fields: {
          // With a mask the other fields stay.
          if (write.containsKey('updateMask')) ...?next[name]?.fields,
          ...update['fields']! as Map<String, Object?>,
          for (final transform
              in (write['updateTransforms'] as List? ?? const [])
                  .cast<Map<String, Object?>>())
            transform['fieldPath']! as String: {
              'timestampValue': now.toIso8601String(),
            },
        },
        version: 'v${++_version}',
      );
    }
    final rules = FakeRules(records, next, now, asker);
    final isAllowed = writes
        .map(nameOf)
        .every(
          (name) =>
              rules.allowsWrite(name) &&
              (knowsPins || !name.contains('/locks/')),
        );
    if (asksRulesFirst && !isAllowed) return refuse();
    for (final write in writes) {
      final name = nameOf(write);
      final wanted = write['currentDocument'] as Map?;
      if (wanted == null) continue;
      if (wanted['exists'] == false && records.containsKey(name)) {
        return reply(409, {
          'error': {'status': 'ALREADY_EXISTS', 'message': 'x'},
        });
      }
      if (wanted['updateTime'] != null &&
          records[name]?.version != wanted['updateTime']) {
        return reply(400, {
          'error': {'status': 'FAILED_PRECONDITION', 'message': 'x'},
        });
      }
    }
    if (!isAllowed) return refuse();
    records
      ..clear()
      ..addAll(next);
    final after = afterCommit;
    afterCommit = null;
    after?.call();
    if (losesNextAnswer) {
      losesNextAnswer = false;
      if (failsAfterLost) nextError = (503, 'UNAVAILABLE');
      failsAfterLost = false;
      final socket = await request.response.detachSocket(writeHeaders: false);
      socket.destroy();
      return;
    }
    return reply(200, {'commitTime': now.toIso8601String()});
  }

  /// As when another phone leaves an account that had no backup yet.
  void removePerson(String uid) {
    _gone.add(uid);
    _people.removeWhere((_, value) => value == uid);
  }

  String name(String path) => '$_root$path';
}
