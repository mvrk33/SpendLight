import 'dart:convert';
import 'dart:io';

import 'package:spendlight/data/backup/cloud/cloud_config.dart';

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
  final records = <String, ({Map<String, Object?> fields, String version})>{};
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

  /// Has a problem of its own right after a lost answer.
  var failsAfterLost = false;

  /// The status and name of an error for the next request to Firestore.
  (int, String)? nextError;
  var acceptsRefresh = true;
  var failsDelete = false;
  var failsCommit = false;
  var refreshes = 0;

  /// Run once, between a read and the commit after it.
  void Function()? beforeCommit;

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
      return reply(200, {
        'localId': uid,
        'email': '$token@example.com',
        'idToken': tokenFor?.call(uid) ?? 'id-$uid-0',
        'refreshToken': 'refresh-$uid',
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
        final uid = token.split('-')[1];
        _gone.add(uid);
        _people.removeWhere((_, value) => value == uid);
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
      return reply(200, {
        'id_token': tokenFor?.call(uid) ?? 'id-$uid-$refreshes',
        'refresh_token': 'refresh-$uid-$refreshes',
        'expires_in': '3600',
      });
    }

    if (nextError case (final status, final name)) {
      nextError = null;
      return reply(status, {
        'error': {'status': name, 'message': 'x'},
      });
    }
    final uid = request.headers
        .value('authorization')!
        .replaceFirst('Bearer id-', '')
        .split('-')
        .first;
    final value = jsonDecode(body) as Map<String, Object?>;
    if (path.endsWith(':batchGet')) {
      final names = (value['documents']! as List).cast<String>();
      if (names.any((n) => !n.startsWith('${_root}users/$uid'))) {
        return reply(403, {
          'error': {'status': 'PERMISSION_DENIED', 'message': 'x'},
        });
      }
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
            }
          else
            {'missing': name},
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
    final writes = (value['writes']! as List).cast<Map<String, Object?>>();
    for (final write in writes) {
      final name =
          (write['delete'] ?? (write['update']! as Map)['name'])! as String;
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
    for (final write in writes) {
      if (write['delete'] case final String name) {
        records.remove(name);
        continue;
      }
      final update = write['update']! as Map<String, Object?>;
      records[update['name']! as String] = (
        fields: {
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

  String name(String path) => '$_root$path';
}
