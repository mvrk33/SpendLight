import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'cloud_config.dart';

enum CloudProblem {
  /// No connection, or it broke off.
  offline,

  /// Google no longer accepts the sign-in.
  signInAgain,

  /// Too much for today, or for the free plan.
  busy,

  /// Somebody else wrote at the same time.
  changedElsewhere,

  /// The rules of the database say no.
  refused,

  /// Google has a problem. Later it will work.
  temporary,

  /// More than a backup may hold.
  tooLarge,

  /// Signed in as somebody else than before.
  otherAccount,

  /// Google's page could not sign anybody in.
  noSignIn,

  /// Nobody knows whether the old or the new password counts now.
  unsurePassword,

  /// The same for a PIN.
  unsurePin,

  /// The lock of the backup was made without its key, so it takes no proof that
  /// this phone has it.
  foreignLock,

  /// The lock is probably open for another phone. It shuts after two minutes.
  busyLock,

  /// A new PIN did not open the backup, and the password before counts again.
  pinUndone,

  /// A new PIN did not open the backup, and there is no way back.
  pinFailed,

  /// It did not, and somebody else had tried it as well.
  pinTaken,
}

final class CloudException implements Exception {
  const CloudException(this.problem);

  final CloudProblem problem;

  @override
  String toString() => 'CloudException(${problem.name})';
}

final class CloudSession {
  const CloudSession({
    required this.uid,
    required this.email,
    required this.refreshToken,
  });

  final String uid;
  final String email;
  final String refreshToken;

  CloudSession withToken(String refreshToken) =>
      CloudSession(uid: uid, email: email, refreshToken: refreshToken);
}

/// One proof of the sign-in, which counts for an hour. The database can hand out
/// something to this one and to no other.
final class CloudToken {
  const CloudToken(this.text, {required this.signIn, required this.issued});

  factory CloudToken.of(String text) {
    try {
      final claims = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(text.split('.')[1]))),
      ) as Map<String, Object?>;
      return CloudToken(
        text,
        signIn: claims['auth_time']! as int,
        issued: claims['iat']! as int,
      );
    } on Object {
      throw const CloudException(CloudProblem.temporary);
    }
  }

  final String text;

  /// The second in which somebody signed in, and the one in which this was made.
  final int signIn;
  final int issued;
}

/// A record as it was read. [fields] is null when there is none.
final class CloudRecord {
  const CloudRecord(this.path, this.fields, this.version, {this.readAt});

  final String path;
  final Map<String, Object?>? fields;

  /// Changes with every write.
  final String? version;

  /// When it was read, by the clock of the server.
  final DateTime? readAt;

  bool get exists => fields != null;
}

final class CloudWrite {
  /// Replaces a record. With [expected] only when it is still the one that was
  /// read, which also means only when it still does not exist.
  const CloudWrite.set(
    this.path,
    Map<String, Object> this.fields, {
    this.expected,
  }) : isPart = false;

  /// Changes only [fields], and leaves the others of the record as they are.
  const CloudWrite.change(
    this.path,
    Map<String, Object> this.fields, {
    this.expected,
  }) : isPart = true;

  const CloudWrite.delete(this.path, {this.expected})
    : fields = null,
      isPart = false;

  final String path;
  final Map<String, Object>? fields;
  final CloudRecord? expected;
  final bool isPart;
}

/// The time at the server, for a field of a [CloudWrite].
const serverTime = _ServerTime();

final class _ServerTime {
  const _ServerTime();
}

/// Talks to Google in plain requests. The Firebase libraries would add far more
/// to the app than the few calls that are needed.
///
/// Never put tokens or answers into errors: they could end up in a report.
class CloudApi {
  CloudApi(this._config, {HttpClient? client, this.onSession})
    : _client = client ?? HttpClient()
        ..connectionTimeout = const Duration(seconds: 20);

  final CloudConfig _config;
  final HttpClient _client;

  /// Called when Google has replaced the token of the session.
  final Future<void> Function(CloudSession session)? onSession;

  String? _idToken;
  String? _idTokenOf;
  DateTime _validUntil = DateTime(0);
  Future<String>? _refreshing;

  String get _root =>
      'projects/${_config.projectId}/databases/(default)/documents';

  Future<CloudSession> signIn(String googleIdToken) async {
    final reply = await _post(
      '${_config.auth}/v1/accounts:signInWithIdp?key=${_config.apiKey}',
      {
        'postBody':
            'id_token=${Uri.encodeQueryComponent(googleIdToken)}'
            '&providerId=google.com',
        'requestUri': 'http://localhost',
        'returnSecureToken': true,
        'returnIdpCredential': false,
      },
    );
    if (reply case {
      'localId': final String uid,
      'idToken': final String idToken,
      'refreshToken': final String refresh,
    }) {
      _keep(uid, idToken, reply['expiresIn']);
      return CloudSession(
        uid: uid,
        email: reply['email'] as String? ?? '',
        refreshToken: refresh,
      );
    }
    throw const CloudException(CloudProblem.temporary);
  }

  void _keep(String uid, String idToken, Object? seconds) {
    _idTokenOf = uid;
    _idToken = idToken;
    // A little early, so that it does not run out on the way.
    _validUntil = DateTime.now().add(
      Duration(seconds: (int.tryParse('$seconds') ?? 3600) - 300),
    );
  }

  void forget() {
    _idToken = null;
    _idTokenOf = null;
  }

  Future<String> _tokenFor(CloudSession session, {bool isFresh = false}) {
    if (!isFresh &&
        _idToken != null &&
        _idTokenOf == session.uid &&
        DateTime.now().isBefore(_validUntil)) {
      return Future.value(_idToken);
    }
    return _refreshing ??= _refresh(session)
        .whenComplete(() => _refreshing = null);
  }

  Future<String> _refresh(CloudSession session) async {
    final reply = await _send(
      '${_config.token}/v1/token?key=${_config.apiKey}',
      utf8.encode(
        'grant_type=refresh_token'
        '&refresh_token=${Uri.encodeQueryComponent(session.refreshToken)}',
      ),
      type: ContentType('application', 'x-www-form-urlencoded'),
      // Every refusal here means the same.
      onRefused: CloudProblem.signInAgain,
    );
    if (reply case {
      'id_token': final String idToken,
      'refresh_token': final String refresh,
    }) {
      _keep(session.uid, idToken, reply['expires_in']);
      if (refresh != session.refreshToken) {
        await onSession?.call(session.withToken(refresh));
      }
      return idToken;
    }
    throw const CloudException(CloudProblem.temporary);
  }

  /// A token that nobody has had before.
  Future<CloudToken> newToken(CloudSession session) async =>
      CloudToken.of(await _tokenFor(session, isFresh: true));

  /// Runs [action] with a valid token, and once more with a new one if Google
  /// does not take it. With [only] it is that token or none.
  Future<T> _signedIn<T>(
    CloudSession session,
    Future<T> Function(String token) action, {
    CloudToken? only,
  }) async {
    if (only != null) return action(only.text);
    try {
      return await action(await _tokenFor(session));
    } on CloudException catch (e) {
      if (e.problem != CloudProblem.signInAgain) rethrow;
      return action(await _tokenFor(session, isFresh: true));
    }
  }

  /// Reads several records at one moment, in the order of [paths]. [isLarge]
  /// allows for the time a whole backup takes.
  Future<List<CloudRecord>> read(
    CloudSession session,
    List<String> paths, {
    bool isLarge = false,
    CloudToken? only,
  }) => _signedIn(session, only: only, (token) async {
    final reply = await _post(
      '${_config.firestore}/v1/$_root:batchGet',
      {
        'documents': [for (final path in paths) '$_root/$path'],
      },
      token: token,
      isLong: isLarge,
    );
    if (reply is! List) throw const CloudException(CloudProblem.temporary);
    final found = <String, CloudRecord>{};
    for (final item in reply.cast<Map<String, Object?>>()) {
      final readAt = DateTime.tryParse('${item['readTime']}');
      if (item['found'] case {'name': final String name}) {
        final document = item['found']! as Map<String, Object?>;
        final path = name.substring(name.indexOf('/documents/') + 11);
        found[path] = CloudRecord(
          path,
          {
            for (final MapEntry(:key, :value)
                in (document['fields'] as Map<String, Object?>? ?? const {})
                    .entries)
              key: _decode(value! as Map<String, Object?>),
          },
          document['updateTime'] as String?,
          readAt: readAt,
        );
      } else if (item['missing'] case final String name) {
        final path = name.substring(name.indexOf('/documents/') + 11);
        found[path] = CloudRecord(path, null, null, readAt: readAt);
      }
    }
    return [
      for (final path in paths)
        // Not being told is not the same as there being nothing.
        found[path] ?? (throw const CloudException(CloudProblem.temporary)),
    ];
  });

  /// Writes everything or nothing.
  Future<void> commit(
    CloudSession session,
    List<CloudWrite> writes, {
    CloudToken? only,
  }) => _signedIn(
    session,
    only: only,
    (token) => _post('${_config.firestore}/v1/$_root:commit', {
      'writes': [for (final write in writes) _encodeWrite(write)],
    }, token: token),
  );

  Map<String, Object?> _encodeWrite(CloudWrite write) {
    final fields = write.fields;
    final name = '$_root/${write.path}';
    final expected = switch (write.expected) {
      null => null,
      CloudRecord(exists: true, :final version) => {'updateTime': version},
      _ => {'exists': false},
    };
    if (fields == null) {
      return {'delete': name, 'currentDocument': ?expected};
    }
    return {
      'update': {
        'name': name,
        'fields': {
          for (final MapEntry(:key, :value) in fields.entries)
            if (value is! _ServerTime) key: _encode(value),
        },
      },
      'updateTransforms': [
        for (final MapEntry(:key, :value) in fields.entries)
          if (value is _ServerTime)
            {'fieldPath': key, 'setToServerValue': 'REQUEST_TIME'},
      ],
      if (write.isPart) 'updateMask': {'fieldPaths': fields.keys.toList()},
      'currentDocument': ?expected,
    };
  }

  /// Removes the account at Firebase. The Google account itself stays.
  Future<void> deleteAccount(CloudSession session) => _signedIn(
    session,
    (token) => _post(
      '${_config.auth}/v1/accounts:delete?key=${_config.apiKey}',
      {'idToken': token},
    ),
  );

  static Map<String, Object?> _encode(Object value) => switch (value) {
    final String text => {'stringValue': text},
    final int number => {'integerValue': '$number'},
    final Uint8List bytes => {'bytesValue': base64Encode(bytes)},
    _ => throw ArgumentError.value(value),
  };

  static Object? _decode(Map<String, Object?> value) => switch (value) {
    {'stringValue': final String text} => text,
    {'integerValue': final Object number} => int.parse('$number'),
    {'bytesValue': final String bytes} => base64Decode(bytes),
    {'timestampValue': final String time} => DateTime.parse(time),
    _ => null,
  };

  Future<Object?> _post(
    String url,
    Object body, {
    String? token,
    bool isLong = false,
  }) => _send(
    url,
    utf8.encode(jsonEncode(body)),
    type: ContentType.json,
    token: token,
    isLong: isLong,
  );

  Future<Object?> _send(
    String url,
    List<int> body, {
    required ContentType type,
    String? token,
    CloudProblem? onRefused,
    bool isLong = false,
  }) async {
    final int status;
    final String text;
    HttpClientRequest? sending;
    try {
      (
        status,
        text,
      ) = await () async {
        final request = await _client.postUrl(Uri.parse(url));
        sending = request;
        request.headers.contentType = type;
        if (token != null) {
          request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
        }
        request
          ..followRedirects = false
          ..contentLength = body.length
          ..add(body);
        final response = await request.close();
        return (
          response.statusCode,
          await response.transform(utf8.decoder).join(),
        );
        // A full backup takes minutes on a slow connection. Reading one back
        // is the same amount, but is asked for with a small request.
      }().timeout(
        isLong
            ? const Duration(minutes: 5)
            : Duration(seconds: 60 + body.length ~/ 30000),
      );
    } on Exception {
      sending?.abort();
      throw const CloudException(CloudProblem.offline);
    }
    Object? reply;
    try {
      reply = text.isEmpty ? const <String, Object?>{} : jsonDecode(text);
    } on FormatException {
      // For example the sign-in page of a hotel network.
      throw const CloudException(CloudProblem.offline);
    }
    if (status == 200) return reply;
    throw CloudException(_problemOf(status, reply, onRefused));
  }

  static CloudProblem _problemOf(
    int status,
    Object? reply,
    CloudProblem? onRefused,
  ) {
    final body = reply is List ? reply.firstOrNull : reply;
    final error = body is Map ? body['error'] : null;
    final (name, message) = error is Map
        ? ('${error['status']}', '${error['message']}')
        : ('', '');
    if (status == 429 || name == 'RESOURCE_EXHAUSTED') return CloudProblem.busy;
    if (status >= 500) return CloudProblem.temporary;
    if (onRefused != null) return onRefused;
    if (status == 401 ||
        name == 'UNAUTHENTICATED' ||
        const [
          'TOKEN_EXPIRED',
          'INVALID_ID_TOKEN',
          'USER_NOT_FOUND',
          'USER_DISABLED',
          'CREDENTIAL_TOO_OLD_LOGIN_AGAIN',
        ].any(message.startsWith)) {
      return CloudProblem.signInAgain;
    }
    if (status == 409 || name == 'FAILED_PRECONDITION') {
      return CloudProblem.changedElsewhere;
    }
    return CloudProblem.refused;
  }

  void close() => _client.close(force: true);
}
