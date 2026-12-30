/// Tries what the rules of the database say about a backup that opens with a
/// PIN, against Google's own Firestore emulator. Started like
/// cloud_rules_test.dart.
///
/// Everything is sent as it goes over the wire, and nothing of the app is used:
/// whoever attacks does not use the app either, and version 1.7.0 has to go on
/// working when the app has changed.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';

import 'cloud_rules_test.dart' show project;

const root = 'projects/$project/databases/(default)/documents';
const accountKey = '0123456789abcdef';

final random = Random(7);
Uint8List noise(int length) =>
    Uint8List.fromList([for (var i = 0; i < length; i++) random.nextInt(256)]);

/// Begins with its name, as in the app.
Uint8List backupKey() => Uint8List.fromList([
  for (var i = 0; i < accountKey.length; i += 2)
    int.parse(accountKey.substring(i, i + 2), radix: 16),
  ...noise(32),
]);
String hex(List<int> bytes) =>
    [for (final b in bytes) b.toRadixString(16).padLeft(2, '0')].join();
Future<Uint8List> sha256(List<int> data) async =>
    Uint8List.fromList((await Sha256().hash(data)).bytes);

/// Stands for the time at the server.
const now = 'now()';

typedef Fields = Map<String, Object>;
typedef Write = Map<String, Object?>;

Map<String, Object?> encoded(Object value) => switch (value) {
  final int number => {'integerValue': '$number'},
  final double number => {'doubleValue': number},
  final Uint8List bytes => {'bytesValue': base64Encode(bytes)},
  final DateTime time => {'timestampValue': time.toUtc().toIso8601String()},
  _ => {'stringValue': '$value'},
};

Object? decoded(Object? value) => switch (value) {
  {'integerValue': final Object number} => int.parse('$number'),
  {'bytesValue': final String bytes} => base64Decode(bytes),
  {'timestampValue': final String time} => DateTime.parse(time),
  {'stringValue': final String text} => text,
  _ => null,
};

/// With [only] just these fields are sent, and the others stay.
Write put(String path, Fields fields, {List<String>? only, Fields? expected}) =>
    {
      'update': {
        'name': '$root/$path',
        'fields': {
          for (final MapEntry(:key, :value) in fields.entries)
            if (value != now) key: encoded(value),
        },
      },
      if (only != null) 'updateMask': {'fieldPaths': only},
      if (fields.containsValue(now))
        'updateTransforms': [
          for (final MapEntry(:key, :value) in fields.entries)
            if (value == now)
              {'fieldPath': key, 'setToServerValue': 'REQUEST_TIME'},
        ],
      'currentDocument': ?expected,
    };

Write gone(String path) => {'delete': '$root/$path'};

/// One sign-in.
class Phone {
  Phone(this.host, this.uid, {int? signedInAt, int? tokenAt, this.token})
    : signIn = signedInAt ?? _clock++,
      issued = tokenAt ?? _clock++;

  /// No two sign-ins have the same time, unless a test wants that.
  static int _clock = DateTime.now().millisecondsSinceEpoch ~/ 1000 - 100000;

  final String host;
  final String uid;
  final int signIn;
  final int issued;
  final String? token;
  static final client = HttpClient();

  String get me => 'users/$uid';

  String get _token {
    String part(Object value) =>
        base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
    return token ??
        '${part({'alg': 'none', 'typ': 'JWT'})}.${part({
          'iss': 'https://securetoken.google.com/$project',
          'aud': project,
          'sub': uid,
          'user_id': uid,
          'iat': issued,
          'exp': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600,
          'auth_time': signIn,
          'firebase': {'sign_in_provider': 'google.com', 'identities': <String, Object>{}},
        })}.';
  }

  Future<(int, Object?)> send(String action, Object body) async {
    final request = await client.postUrl(
      Uri.parse('http://$host/v1/$root$action'),
    );
    request.headers
      ..contentType = ContentType.json
      ..set('authorization', 'Bearer $_token');
    request.write(jsonEncode(body));
    final reply = await request.close();
    final text = await utf8.decodeStream(reply);
    return (reply.statusCode, jsonDecode(text));
  }

  Future<int> commit(List<Write> writes) async {
    final (status, reply) = await send(':commit', {'writes': writes});
    // A mistake in a test must not look like a refusal.
    if (status == 400 && !'$reply'.contains('FAILED_PRECONDITION')) {
      throw StateError('$reply');
    }
    return status;
  }

  /// The fields, null when there is no such record. Throws when refused.
  Future<Map<String, Object?>?> read(String path) async {
    final found = await _found(path);
    if (found == null) return null;
    return {
      for (final MapEntry(:key, :value)
          in (found['fields'] as Map? ?? const {}).entries)
        '$key': decoded(value),
    };
  }

  /// For a write that only counts if nobody else wrote since.
  Future<Fields> asRead(String path) async =>
      switch ((await _found(path))?['updateTime']) {
        final String time => {'updateTime': time},
        _ => {'exists': false},
      };

  Future<Map<Object?, Object?>?> _found(String path) async {
    final (status, reply) = await send(':batchGet', {
      'documents': ['$root/$path'],
    });
    final first = reply is List ? reply.first as Map : reply! as Map;
    if (status == 403 || first.containsKey('error')) throw const Refused();
    return first['found'] as Map?;
  }
}

final class Refused implements Exception {
  const Refused();
}

/// The parts of one PIN, as the app makes them. [check] stands for what
/// Argon2id makes of the PIN.
class Lock {
  Lock(
    this.owner, {
    Uint8List? key,
    String? proof,
    Uint8List? check,
    String? id,
  }) : id = id ?? hex(noise(8)),
       key = key ?? backupKey(),
       proof = proof ?? hex(noise(32)),
       check = check ?? noise(32);

  final String owner;
  final String id;
  final Uint8List key;
  final String proof;
  final Uint8List check;

  String get path => 'users/$owner/locks/$id';
  String get keyPath => '$path/about/key';
  String get triesPath => '$path/about/tries';
  String get resetPath => '$path/about/reset';
  String answerPath(int n) => '$path/answers/$n';

  Fields get account => {
    'format': 2,
    'key': accountKey,
    'lock': id,
    'salt': Uint8List(16),
    'memory': 65536,
    'passes': 3,
    'digits': 4,
    'savedAt': now,
  };
  Fields get secret => {'check': check, 'proof': proof};
  Fields get tries => {'n': 0, 'count': 0, 'at': now};

  Write get putSecret => put(path, secret);
  Write get putKey => put(keyPath, {'key': key});
  Write get putTries => put(triesPath, tries);

  List<Write> get parts => [putSecret, putKey, putTries];

  /// For an account that is new or has a password.
  List<Write> get begin => [put('users/$owner', account), ...parts];

  List<Write> end([int n = 0]) => [
    gone(path),
    gone(keyPath),
    gone(triesPath),
    gone(resetPath),
    gone(answerPath(n)),
  ];

  /// Says that whoever changes this holds the key.
  Future<Uint8List> get left => sha256(utf8.encode('left $id$proof'));
  Future<Uint8List> stop(String wish) =>
      sha256(utf8.encode('stop $id$wish$proof'));

  Fields answer(Phone phone, Uint8List given, {String kind = 'pin'}) => {
    'kind': kind,
    'given': given,
    'signIn': phone.signIn,
    'token': phone.issued,
  };

  /// The [n]th answer, which is the [count]th since the last right one.
  List<Write> give(
    Phone phone,
    int n,
    Uint8List given, {
    int? count,
    String kind = 'pin',
  }) => [
    put(answerPath(n), answer(phone, given, kind: kind)),
    put(triesPath, {'n': n, 'count': count ?? n, 'at': now}),
    gone(answerPath(n - 1)),
  ];

  List<Write> close(int n) => [
    put(triesPath, {'n': n, 'count': 0, 'at': now}),
    gone(answerPath(n - 1)),
  ];
}

/// What version 1.7.0 writes for its password.
Fields passwordAccount({String key = accountKey, int size = 300}) => {
  'format': 1,
  'key': key,
  'box': Uint8List(size),
  'savedAt': now,
};

/// Everything that version 1.7.0 deletes.
List<Write> oldDelete(String me) => [
  for (var slot = 0; slot < 4; slot++) ...[
    for (var part = 0; part < 8; part++) gone('$me/slots/$slot/parts/$part'),
    gone('$me/slots/$slot'),
  ],
  gone(me),
];

List<Write> oldBackup(String me, int slot) {
  final id = hex(noise(8));
  return [
    put('$me/slots/$slot', {
      'id': id,
      'key': accountKey,
      'parts': 1,
      'size': 100,
      'about': Uint8List(200),
      'savedAt': now,
    }),
    put('$me/slots/$slot/parts/0', {'id': id, 'data': Uint8List(100)}),
  ];
}

void main() {
  final host = Platform.environment['FIRESTORE_EMULATOR_HOST'];
  if (host == null) {
    test('rules', () {}, skip: 'The Firestore emulator is not running');
    return;
  }

  var people = 0;
  late String uid;
  late String me;
  late Phone mine;

  /// Has the Google account and nothing else.
  late Phone thief;

  /// Does what no rule allows, to set the clock back.
  late Phone google;
  late Lock lock;

  setUp(() {
    uid = 'pin${DateTime.now().microsecondsSinceEpoch}n${people++}';
    me = 'users/$uid';
    mine = Phone(host, uid);
    thief = Phone(host, uid);
    google = Phone(host, uid, token: 'owner');
    lock = Lock(uid);
  });

  Future<void> works(
    Phone phone,
    List<Write> writes, [
    String why = '',
  ]) async => expect(await phone.commit(writes), 200, reason: why);
  Future<void> fails(String why, Phone phone, List<Write> writes) async =>
      expect(await phone.commit(writes), 403, reason: why);
  Future<void> cannotRead(String why, Phone phone, String path) =>
      expectLater(phone.read(path), throwsA(isA<Refused>()), reason: why);
  Future<void> start() => works(mine, lock.begin, 'a new PIN');

  /// Makes a time in a record [ago] in the past.
  Future<void> wasAgo(String path, String field, Duration ago) =>
      works(google, [
        put(path, {field: DateTime.now().subtract(ago)}, only: [field]),
      ]);
  Future<void> setTries(int n, int count, {Duration ago = Duration.zero}) =>
      works(google, [
        put(lock.triesPath, {
          'n': n,
          'count': count,
          'at': DateTime.now().subtract(ago),
        }),
      ]);

  /// The two minutes in which nobody else may answer are over.
  Future<void> waited() =>
      wasAgo(lock.triesPath, 'at', const Duration(seconds: 121));
  Future<List<Write>> change(Lock from, Lock to, {int n = 0}) async => [
    put(me, {...to.account, 'left': await from.left}),
    ...to.parts,
    ...from.end(n),
  ];
  Fields wish(Uint8List seal, [String id = 'abababababababab']) => {
    'id': id,
    'seal': seal,
    'askedAt': now,
  };

  group('with a PIN', () {
    test('a new phone gets the key with the right one', () async {
      await start();
      final account = await mine.read(me);
      expect(account!['lock'], lock.id);
      expect(account['salt'], hasLength(16));
      await cannotRead('no answer yet', mine, lock.keyPath);
      await works(mine, lock.give(mine, 1, noise(32)));
      await cannotRead('a wrong answer', mine, lock.keyPath);
      await works(mine, lock.give(mine, 2, lock.check));
      expect((await mine.read(lock.keyPath))!['key'], lock.key);
      expect((await mine.read(lock.triesPath))!['count'], 2);
      await works(mine, lock.close(3));
      expect((await mine.read(lock.triesPath))!['count'], 0);
      await cannotRead('closed again', mine, lock.keyPath);
      // And the next phone.
      final next = Phone(host, uid);
      await works(next, lock.give(next, 4, lock.check, count: 1));
      expect((await next.read(lock.keyPath))!['key'], lock.key);
    });

    test('a phone with the key sets another one', () async {
      await start();
      await works(mine, lock.give(mine, 1, noise(32)));
      await works(mine, [put(lock.resetPath, wish(noise(32)))]);
      final next = Lock(uid, key: lock.key, proof: lock.proof);
      await works(mine, await change(lock, next, n: 1));
      for (final path in [
        lock.path,
        lock.keyPath,
        lock.triesPath,
        lock.resetPath,
        lock.answerPath(1),
      ]) {
        expect(await google.read(path), isNull, reason: path);
      }
      await works(mine, next.give(mine, 1, next.check));
      expect((await mine.read(next.keyPath))!['key'], lock.key);
      // Again, with what is left of the last time still in the account.
      final last = Lock(uid, key: lock.key, proof: lock.proof);
      await works(mine, await change(next, last, n: 1));
    });

    test('from a password to a PIN and back', () async {
      await works(mine, [put(me, passwordAccount())]);
      await works(mine, oldBackup(me, 0));
      await works(mine, lock.begin);
      await works(mine, oldBackup(me, 1));
      await works(mine, [
        put(me, {...passwordAccount(), 'left': await lock.left}),
        ...lock.end(),
      ]);
      await works(mine, oldBackup(me, 2));
      expect(await google.read(lock.keyPath), isNull);
      // Version 1.7.0 with its own new password after that.
      await works(mine, [put(me, passwordAccount(size: 310))]);
      await works(mine, Lock(uid).begin);
    });

    test('everything can be deleted, with the Google account alone', () async {
      await start();
      await works(mine, oldBackup(me, 0));
      await works(thief, lock.give(thief, 1, noise(32)));
      await works(thief, [...oldDelete(me), ...lock.end(1)]);
      for (final path in [me, lock.path, lock.keyPath, '$me/slots/0']) {
        expect(await google.read(path), isNull, reason: path);
      }
      await works(mine, [put(me, passwordAccount())]);
    });
  });

  group('version 1.7.0', () {
    test('goes on with an account that has a PIN, and harms nothing', () async {
      await start();
      for (var slot = 0; slot < 4; slot++) {
        await works(mine, oldBackup(me, slot), 'a backup');
      }
      final account = (await mine.read(me))!;
      // It compares the first, and shows "made by a newer version" for the
      // second before it looks at anything else.
      expect(account['key'], accountKey);
      expect(account['format'], 2);
      await fails('its new password', mine, [put(me, passwordAccount())]);
      await fails('its deletion of everything', mine, oldDelete(me));
      expect(await mine.read(me), account);
      expect(await mine.read('$me/slots/3'), isNotNull);
      expect((await google.read(lock.keyPath))!['key'], lock.key);
      expect(
        await mine.commit([
          put(me, passwordAccount(), expected: {'exists': false}),
        ]),
        isNot(200),
        reason: 'its first password',
      );
    });

    test('and has everything it had with a password', () async {
      await works(mine, [
        put(me, passwordAccount(), expected: {'exists': false}),
      ]);
      await works(mine, oldBackup(me, 0));
      await works(mine, [put(me, passwordAccount(size: 320))]);
      await works(mine, oldDelete(me));
      await works(mine, oldDelete(me), 'where there is nothing');
    });
  });

  group('guessing', () {
    test('ends after ten for a day, and after thirty for good', () async {
      await start();
      for (var n = 1; n <= 10; n++) {
        await works(thief, lock.give(thief, n, noise(32)), '$n');
      }
      await fails('the eleventh', thief, lock.give(thief, 11, noise(32)));
      await fails('also the right one', mine, lock.give(mine, 11, lock.check));
      await wasAgo(
        lock.triesPath,
        'at',
        const Duration(hours: 23, minutes: 59),
      );
      await fails('too early', mine, lock.give(mine, 11, lock.check));
      await wasAgo(lock.triesPath, 'at', const Duration(hours: 24, seconds: 1));
      await works(thief, lock.give(thief, 11, noise(32)));
      await works(thief, lock.give(thief, 12, noise(32)), 'no wait in between');

      await setTries(19, 19);
      await works(thief, lock.give(thief, 20, noise(32)));
      await fails('after twenty', thief, lock.give(thief, 21, noise(32)));
      await setTries(20, 20, ago: const Duration(days: 1, seconds: 1));
      await works(thief, lock.give(thief, 21, noise(32)));

      await setTries(29, 29);
      await works(mine, lock.give(mine, 30, lock.check));
      expect((await mine.read(lock.keyPath))!['key'], lock.key);
      await setTries(30, 30, ago: const Duration(days: 900));
      await fails('after thirty', mine, lock.give(mine, 31, lock.check));
      // A phone with the key can still set another.
      await works(
        mine,
        await change(lock, Lock(uid, key: lock.key, proof: lock.proof), n: 30),
      );
    });

    test('a right answer that nobody closed is none', () async {
      await start();
      await setTries(8, 8);
      // The connection breaks after each of these.
      await works(mine, lock.give(mine, 9, lock.check));
      final next = Phone(host, uid);
      await waited();
      await works(next, lock.give(next, 10, lock.check, count: 1));
      await cannotRead('another phone answered', mine, lock.keyPath);
      expect((await next.read(lock.keyPath))!['key'], lock.key);
      for (var n = 11; n < 25; n++) {
        if (n == 11) await waited();
        await works(mine, lock.give(mine, n, lock.check, count: 1), '$n');
      }
      // Also when no guess would be taken any more.
      for (final count in [10, 30]) {
        await setTries(24, count);
        await fails('one more', mine, [
          ...lock.give(mine, 25, lock.check, count: count + 1),
        ]);
        await fails('from 0', mine, lock.give(mine, 25, lock.check, count: 0));
        await fails('two at once', mine, [
          put(lock.answerPath(25), lock.answer(mine, lock.check)),
          put(lock.triesPath, {'n': 25, 'count': 1, 'at': now}),
        ]);
      }
      await waited();
      await works(thief, lock.give(thief, 25, noise(32), count: 1));
      await cannotRead('the next one is a guess', thief, lock.keyPath);
      await fails('and is counted', thief, [
        ...lock.give(thief, 26, noise(32), count: 1),
      ]);
      await works(thief, lock.give(thief, 26, noise(32), count: 2));
    });

    test('a wrong or missing answer before gives nothing back', () async {
      await start();
      final ticket = noise(32);
      for (final count in [5, 10, 30]) {
        await setTries(0, count);
        await fails('none before, $count', thief, [
          ...lock.give(thief, 1, lock.check, count: 1),
        ]);
      }
      await setTries(0, 4);
      await works(thief, lock.give(thief, 1, noise(32), count: 5));
      await fails('a wrong one before', thief, [
        ...lock.give(thief, 2, lock.check, count: 1),
      ]);
      // The ticket of a wish is not the PIN.
      await works(thief, [put(lock.resetPath, wish(await sha256(ticket)))]);
      await wasAgo(lock.resetPath, 'askedAt', const Duration(days: 4));
      await works(thief, [
        ...lock.give(thief, 2, ticket, count: 5, kind: 'reset'),
      ]);
      await fails('a wish before', thief, [
        ...lock.give(thief, 3, noise(32), count: 1),
      ]);
      // Closed once, the right one is gone.
      await waited();
      await works(mine, lock.give(mine, 3, lock.check, count: 6));
      await works(mine, lock.close(4));
      await works(thief, lock.give(thief, 5, noise(32), count: 1));
      await fails('closed before', thief, [
        ...lock.give(thief, 6, noise(32), count: 1),
      ]);
    });

    test('is always counted', () async {
      await start();
      await works(thief, lock.give(thief, 1, noise(32)));
      final [answer, tries, clear] = lock.give(thief, 2, lock.check);
      await fails('without the count', thief, [answer, clear]);
      await fails('with nothing but the count', thief, [tries, clear]);
      await fails('with the last one still there', thief, [answer, tries]);
      for (final (why, n, count) in [
        ('not counted', 2, 1),
        ('counted from the start', 2, 0),
        ('counted backwards', 2, -1),
        ('counted twice', 2, 3),
        ('the same number', 1, 2),
        ('a number left out', 3, 2),
        ('a number back', 0, 2),
      ]) {
        await fails(why, thief, [
          put(lock.answerPath(n), lock.answer(thief, lock.check)),
          put(lock.triesPath, {'n': n, 'count': count, 'at': now}),
          if (n != 1) gone(lock.answerPath(1)),
        ]);
      }
      await fails('an answer at another number', thief, [
        put(lock.answerPath(3), lock.answer(thief, lock.check)),
        tries,
        clear,
      ]);
      await fails('two answers for one', thief, [
        answer,
        put(lock.answerPath(3), lock.answer(thief, noise(32))),
        tries,
        clear,
      ]);
      await fails('two counts in one step', thief, [
        answer,
        tries,
        clear,
        ...lock.give(thief, 3, noise(32)),
      ]);
      await fails('a time of its own', thief, [
        answer,
        put(lock.triesPath, {
          'n': 2,
          'count': 2,
          'at': DateTime.now().subtract(const Duration(days: 2)),
        }),
        clear,
      ]);
      await fails('the old time', thief, [
        answer,
        put(lock.triesPath, {'n': 2, 'count': 2}, only: ['n', 'count']),
        clear,
      ]);
      await fails('something else in it', thief, [
        answer,
        put(lock.triesPath, {'n': 2, 'count': 2, 'at': now, 'x': 1}),
        clear,
      ]);
      await fails('a count started again', thief, lock.close(2));
      await fails('a count started again beside an answer', thief, [
        answer,
        put(lock.triesPath, {'n': 2, 'count': 0, 'at': now}),
        clear,
      ]);
      await fails('a count taken away', thief, [gone(lock.triesPath)]);
      await fails('a count made anew', thief, [
        gone(lock.triesPath),
        lock.putTries,
      ]);
      await fails('a count written over', thief, [lock.putTries]);
      await works(thief, [answer, tries, clear], 'it was only the changes');
    });

    test('with other numbers than whole ones is refused', () async {
      Fields tries(num n, num count) => {'n': n, 'count': count, 'at': now};
      for (final (n, count) in [(0.0, 0), (0, 0.0)]) {
        await fails('a beginning with $n and $count', thief, [
          put(me, lock.account),
          lock.putSecret,
          lock.putKey,
          put(lock.triesPath, tries(n, count)),
        ]);
      }
      await start();
      // The rules see a 1.0 as the 1 it should be, but its answer has another
      // name, which no phone would think of taking away.
      for (final name in ['1.0', '1']) {
        for (final (n, count) in <(num, num)>[(1.0, 1), (1, 1.0), (1.0, 1.0)]) {
          await fails('answer $name with $n and $count', thief, [
            put('${lock.path}/answers/$name', lock.answer(thief, noise(32))),
            put(lock.triesPath, tries(n, count)),
          ]);
        }
      }
      await works(mine, lock.give(mine, 1, lock.check));
      await fails('closed with a 0.0', mine, [
        put(lock.triesPath, tries(2, 0.0)),
        gone(lock.answerPath(1)),
      ]);
      expect((await mine.read(lock.keyPath))!['key'], lock.key);
      await works(mine, lock.close(2));
      await works(thief, [gone(me), ...lock.end(2)]);
    });

    test('many at once count as well', () async {
      await start();
      final done = await Future.wait([
        for (var i = 0; i < 25; i++)
          thief.commit(lock.give(thief, 1, noise(32))),
      ]);
      expect(done.where((status) => status == 200), hasLength(1));
      expect((await mine.read(lock.triesPath))!['count'], 1);

      // Several that each go on with the number they find.
      Future<int> guess() async {
        var taken = 0;
        for (var i = 0; i < 12; i++) {
          final n = (await thief.read(lock.triesPath))!['n']! as int;
          final status = await thief.commit(lock.give(thief, n + 1, noise(32)));
          if (status == 200) taken++;
        }
        return taken;
      }

      final taken = await Future.wait([for (var i = 0; i < 6; i++) guess()]);
      expect(taken.fold(0, (sum, one) => sum + one), 9);
      expect((await mine.read(lock.triesPath))!['count'], 10);
    }, timeout: const Timeout(Duration(minutes: 1)));

    test('gets no answer from anything but an answer', () async {
      await start();
      await works(mine, lock.give(mine, 1, noise(32)));
      for (final phone in [mine, thief]) {
        await cannotRead('check and proof', phone, lock.path);
        await cannotRead('an answer', phone, lock.answerPath(1));
        await cannotRead(
          'an answer that is not there',
          phone,
          lock.answerPath(2),
        );
        await cannotRead('the key', phone, lock.keyPath);
      }
      for (final (why, given) in [
        ('wrong', noise(32)),
        ('right', lock.check),
      ]) {
        await fails('$why check over the old one', thief, [
          put(lock.path, {'check': given}, only: ['check']),
        ]);
        await fails('a $why check in full', thief, [
          put(lock.path, {'check': given, 'proof': lock.proof}),
        ]);
      }
      await fails('an answer that is too short', thief, [
        put(lock.answerPath(2), lock.answer(thief, Uint8List(0))),
        ...lock.give(thief, 2, noise(32)).skip(1),
      ]);
      await fails('an answer that is text', thief, [
        put(lock.answerPath(2), {
          ...lock.answer(thief, noise(32)),
          'given': 'x' * 32,
        }),
        ...lock.give(thief, 2, noise(32)).skip(1),
      ]);
      await fails('an answer with something else', thief, [
        put(lock.answerPath(2), {...lock.answer(thief, noise(32)), 'x': 1}),
        ...lock.give(thief, 2, noise(32)).skip(1),
      ]);
      await fails(
        'another kind',
        thief,
        lock.give(thief, 2, lock.check, kind: 'other'),
      );
      await fails('a reset without a wish', thief, [
        ...lock.give(thief, 2, lock.check, count: 1, kind: 'reset'),
      ]);
      for (final parent in [me, lock.path]) {
        for (final name in ['locks', 'about', 'answers', 'slots', 'users']) {
          for (final all in [true, false]) {
            final (status, _) = await thief.send(
              '${parent == me ? '/$me' : '/${lock.path}'}:runQuery',
              {
                'structuredQuery': {
                  'from': [
                    {'collectionId': name, 'allDescendants': all},
                  ],
                },
              },
            );
            expect(status, 403, reason: '$name below $parent');
          }
        }
      }
    });
  });

  group('while it is open', () {
    test('only the phone that answered gets the key', () async {
      await start();
      await works(mine, lock.give(mine, 1, lock.check));
      await cannotRead('another sign-in', thief, lock.keyPath);
      await cannotRead(
        'a sign-in of the same second',
        Phone(host, uid, signedInAt: mine.signIn),
        lock.keyPath,
      );
      await cannotRead(
        'a token of the same second',
        Phone(host, uid, tokenAt: mine.issued),
        lock.keyPath,
      );
      await cannotRead('somebody else', Phone(host, 'x$uid'), lock.keyPath);
      await cannotRead(
        'somebody else with the same times',
        Phone(host, 'x$uid', signedInAt: mine.signIn, tokenAt: mine.issued),
        lock.keyPath,
      );
      await fails('its count from the start', thief, lock.close(2));
      await fails('the same answer once more', thief, [
        put(
          lock.answerPath(1),
          {'signIn': thief.signIn, 'token': thief.issued},
          only: ['signIn', 'token'],
        ),
      ]);
      expect((await mine.read(lock.keyPath))!['key'], lock.key);
      await fails('an answer in the name of another', thief, [
        ...lock.give(mine, 2, noise(32)),
      ]);
      for (final field in ['signIn', 'token']) {
        await fails('an answer with a $field that is not its own', thief, [
          put(lock.answerPath(2), {
            ...lock.answer(thief, noise(32)),
            field: lock.answer(mine, noise(32))[field]!,
          }),
          ...lock.give(thief, 2, noise(32)).skip(1),
        ]);
      }
      for (final (why, n, count) in [
        ('the same number', 1, 0),
        ('a number left out', 3, 0),
        ('more than ten guesses to come', 2, -5),
        ('something else', 2, 1),
      ]) {
        await fails('beginning again with $why', mine, [
          put(lock.triesPath, {'n': n, 'count': count, 'at': now}),
          gone(lock.answerPath(1)),
        ]);
      }
      await fails('beginning again beside an answer', mine, [
        put(lock.answerPath(2), lock.answer(mine, lock.check)),
        ...lock.close(2),
      ]);
      // Nobody else comes in between.
      await fails('another answer', thief, lock.give(thief, 2, noise(32)));
      expect((await mine.read(lock.keyPath))!['key'], lock.key);
      await works(mine, lock.give(mine, 2, noise(32)), 'one of its own');
      await cannotRead('after another answer', mine, lock.keyPath);
      await cannotRead('and not for that one', thief, lock.keyPath);
    });

    test('nobody takes the right answer away', () async {
      await start();
      for (var round = 0; round < 10; round++) {
        final n = 2 * round + 1;
        await works(mine, lock.give(mine, n, lock.check, count: 1));
        for (final phone in [thief, mine]) {
          await fails('the answer alone', phone, [gone(lock.answerPath(n))]);
          await fails('with the one before', phone, [
            gone(lock.answerPath(n)),
            gone(lock.answerPath(n - 1)),
          ]);
        }
        for (final count in [0, 1, 2]) {
          await fails('a guess after it, counted as $count', thief, [
            ...lock.give(thief, n + 1, noise(32), count: count),
          ]);
        }
        expect((await mine.read(lock.keyPath))!['key'], lock.key);
        await works(mine, lock.close(n + 1));
      }
      expect((await mine.read(lock.triesPath))!['count'], 0);

      // The same second of only one of the two is not enough.
      await works(mine, lock.give(mine, 21, lock.check, count: 1));
      for (final phone in [
        Phone(host, uid, signedInAt: mine.signIn),
        Phone(host, uid, tokenAt: mine.issued),
      ]) {
        await fails('nearly the same', phone, lock.give(phone, 22, noise(32)));
      }
      // A phone that went away does not keep the others out.
      await wasAgo(lock.triesPath, 'at', const Duration(seconds: 110));
      await fails('too early', thief, lock.give(thief, 22, noise(32)));
      await waited();
      await works(thief, lock.give(thief, 22, noise(32), count: 1));

      // A wrong answer stays as well, but keeps nobody out.
      await fails('a wrong one', thief, [gone(lock.answerPath(22))]);
      await works(mine, lock.give(mine, 23, lock.check, count: 2));
      expect((await mine.read(lock.keyPath))!['key'], lock.key);
    });

    test('nor the ticket of a forgotten PIN', () async {
      await start();
      final ticket = noise(32);
      await works(mine, [put(lock.resetPath, wish(await sha256(ticket)))]);
      await wasAgo(lock.resetPath, 'askedAt', const Duration(days: 4));
      final answer = lock.give(mine, 1, ticket, count: 0, kind: 'reset');
      await works(mine, answer);
      await fails('taken away', thief, [gone(lock.answerPath(1))]);
      await fails('a guess', thief, lock.give(thief, 2, noise(32), count: 1));
      expect((await mine.read(lock.keyPath))!['key'], lock.key);
      // Once it is stopped it keeps nobody out.
      await works(mine, [
        put(
          lock.resetPath,
          {'stop': await lock.stop('abababababababab')},
          only: ['stop'],
        ),
      ]);
      await works(thief, lock.give(thief, 2, noise(32), count: 1));
    });

    test('the check of a new PIN cannot be spoiled', () async {
      await start();
      final next = Lock(uid, key: lock.key, proof: lock.proof);
      await works(mine, await change(lock, next));
      // Guesses before it only have to be counted along.
      await works(thief, next.give(thief, 1, noise(32)));
      await fails('the number it read', mine, next.give(mine, 1, next.check));
      await works(mine, next.give(mine, 2, next.check));
      await fails('away', thief, [gone(next.answerPath(2))]);
      await fails('over', thief, next.give(thief, 3, noise(32), count: 1));
      expect((await mine.read(next.keyPath))!['key'], lock.key);
    });

    test('it shuts by itself', () async {
      await start();
      await works(mine, lock.give(mine, 1, lock.check));
      await wasAgo(lock.triesPath, 'at', const Duration(seconds: 100));
      expect((await mine.read(lock.keyPath))!['key'], lock.key);
      await wasAgo(lock.triesPath, 'at', const Duration(seconds: 121));
      await cannotRead('after two minutes', mine, lock.keyPath);
      await fails('beginning again', mine, lock.close(2));
      // The right answer lies there still. Nobody can use it.
      await fails('the old answer once more', thief, [
        put(lock.triesPath, {'n': 2, 'count': 2, 'at': now}),
      ]);
      await fails('the old answer with a new time', thief, [
        put(lock.triesPath, {'at': now}, only: []),
      ]);
      await fails('the old answer under a new number', thief, [
        put(lock.answerPath(2), {
          'kind': 'pin',
          'signIn': thief.signIn,
          'token': thief.issued,
        }),
        ...lock.give(thief, 2, noise(32)).skip(1),
      ]);
    });
  });

  group('without the PIN', () {
    test('no lock is changed or taken away', () async {
      await start();
      final other = Lock(uid);
      final wrong = noise(32);
      final account = put(me, {...other.account, 'left': wrong});
      await fails('another lock without a proof', thief, [
        put(me, other.account),
        ...other.parts,
        ...lock.end(),
      ]);
      await fails('another lock with a wrong one', thief, [
        account,
        ...other.parts,
        ...lock.end(),
      ]);
      await fails('its own proof', thief, [
        put(me, {...other.account, 'left': await other.left}),
        ...other.parts,
        ...lock.end(),
      ]);
      await fails('another lock beside the old one', thief, [
        account,
        ...other.parts,
      ]);
      await fails('only the name', thief, [
        put(me, {'lock': other.id}, only: ['lock']),
      ]);
      await fails('only another salt', thief, [
        put(me, {'salt': noise(16)}, only: ['salt']),
      ]);
      await fails('the same again', thief, [put(me, lock.account)]);
      await fails('a password', thief, [
        put(me, passwordAccount()),
        ...lock.end(),
      ]);
      await fails('a password with a wrong proof', thief, [
        put(me, {...passwordAccount(), 'left': wrong}),
        ...lock.end(),
      ]);
      await fails('a lock nobody uses', thief, other.parts);
      for (final part in other.parts) {
        await fails('a part of a lock nobody uses', thief, [part]);
      }
      for (final (why, writes) in [
        ('the lock', [gone(lock.path)]),
        ('the key', [gone(lock.keyPath)]),
        ('the count', [gone(lock.triesPath)]),
        ('all of it', lock.end()),
        ('the account', [gone(me)]),
        ('the account and the lock', [gone(me), gone(lock.path)]),
        ('the account and the key', [gone(me), gone(lock.keyPath)]),
        ('all but the key', [gone(me), gone(lock.path), gone(lock.triesPath)]),
      ]) {
        await fails('$why taken away', thief, writes);
      }
      expect(await mine.read(me), isNotNull);
    });

    test('no lock of one\'s own comes in front of the key', () async {
      await start();
      final same = Lock(uid, id: lock.id);
      final first = gone(me);
      final renew = put(me, lock.account);
      for (final (why, writes) in [
        ('another check', [gone(lock.path), same.putSecret]),
        ('in the other order', [same.putSecret, gone(lock.path)]),
        ('with the account', [first, gone(lock.path), renew, same.putSecret]),
        (
          'with the account last',
          [gone(lock.path), same.putSecret, first, renew],
        ),
        (
          'with the count',
          [
            first,
            gone(lock.path),
            gone(lock.triesPath),
            renew,
            same.putSecret,
            same.putTries,
          ],
        ),
        ('the account anew', [first, renew]),
        ('the count anew', [first, gone(lock.triesPath), renew, lock.putTries]),
        (
          'all but the key',
          [
            first,
            gone(lock.path),
            gone(lock.triesPath),
            put(me, passwordAccount()),
          ],
        ),
      ]) {
        await fails(why, thief, writes);
      }
      expect((await google.read(lock.path))!['check'], lock.check);

      // Parts that are missing, which the rules never let happen, do not come
      // back from anybody.
      for (final (path, part) in [
        (lock.path, same.putSecret),
        (lock.triesPath, lock.putTries),
        (lock.keyPath, same.putKey),
      ]) {
        final before = (await google.read(path))!;
        await works(google, [gone(path)]);
        await fails('$path again', thief, [part]);
        await works(google, [
          put(path, {
            for (final MapEntry(:key, :value) in before.entries) key: value!,
          }),
        ]);
      }

      // Even if a key was left behind, no lock can be put in front of it.
      await works(google, [gone(me), gone(lock.path), gone(lock.triesPath)]);
      await fails('a lock before a key that was left', thief, [
        put(me, lock.account),
        same.putSecret,
        same.putTries,
      ]);
      await works(google, [put(me, passwordAccount())]);
      await fails('and not after a password', thief, [
        put(me, lock.account),
        same.putSecret,
        same.putTries,
      ]);
      await works(google, [gone(lock.keyPath), lock.putSecret]);
      await fails('nor a key behind a lock that was left', thief, [
        put(me, lock.account),
        same.putKey,
        same.putTries,
      ]);
    });

    test('a proof counts for one lock and for nothing else', () async {
      await start();
      final next = Lock(uid, key: lock.key, proof: lock.proof);
      await works(mine, await change(lock, next));
      final other = Lock(uid);
      await fails('the proof that lies in the account', thief, [
        put(me, {...other.account, 'left': await lock.left}),
        ...other.parts,
        ...next.end(),
      ]);
      await fails('the same, without naming it', thief, [
        put(
          me,
          other.account,
          only: [
            for (final name in other.account.keys)
              if (name != 'savedAt') name,
          ],
        ),
        ...other.parts,
        ...next.end(),
      ]);

      // What stops a wish can be read by all. It must not be a proof as well.
      await works(thief, [put(next.resetPath, wish(noise(32), next.id))]);
      final stop = await next.stop(next.id);
      await works(mine, [
        put(next.resetPath, {'stop': stop}, only: ['stop']),
      ]);
      await fails('what stopped a wish', thief, [
        put(me, {...other.account, 'left': stop}),
        ...other.parts,
        ...next.end(),
      ]);
      expect((await google.read(next.keyPath))!['key'], lock.key);
    });

    test('nothing comes of thousands of steps in any order', () async {
      await start();
      final others = [Lock(uid), Lock(uid, id: lock.id)];
      final seal = noise(32);
      var turned = 0;
      Write step() {
        final it = [lock, ...others][random.nextInt(3)];
        final n = random.nextInt(4);
        final (path, fields) = switch (random.nextInt(9)) {
          0 => (me, it.account),
          1 => (me, passwordAccount()),
          2 => (it.path, others[random.nextInt(2)].secret),
          3 => (it.keyPath, {'key': others.first.key}),
          4 => (it.triesPath, {'n': n, 'count': random.nextInt(4), 'at': now}),
          5 => (it.triesPath, it.tries),
          6 => (
            it.answerPath(n),
            it.answer(thief, others[random.nextInt(2)].check),
          ),
          7 => (it.resetPath, wish(seal)),
          _ => (me, {...it.account, 'left': noise(32)}),
        };
        if (random.nextInt(5) < 2) return gone(path);
        return put(
          path,
          fields,
          only: random.nextInt(4) > 0
              ? null
              : [
                  for (final MapEntry(:key, :value) in fields.entries)
                    if (value != now && random.nextBool()) key,
                ],
        );
      }

      List<Write> batch() {
        // Sometimes a whole that nearly fits, or it would hardly ever get far.
        final it = others[random.nextInt(2)];
        final writes = switch (random.nextInt(6)) {
          0 => [...it.begin, ...lock.end()],
          1 => it.begin,
          2 => [gone(me), ...lock.end()],
          3 => it.give(thief, 1 + random.nextInt(3), it.check),
          _ => <Write>[],
        };
        if (writes.isNotEmpty && random.nextInt(3) > 0) {
          writes.removeAt(random.nextInt(writes.length));
        }
        return [
          ...writes,
          for (var i = random.nextInt(4); i >= 0; i--)
            if (writes.isEmpty || random.nextBool()) step(),
        ]..shuffle(random);
      }

      for (var i = 0; i < 4000; i++) {
        final writes = batch();
        if (writes.isEmpty) continue;
        final status = await thief.commit(writes);
        if (status != 200) continue;
        turned++;
        final left = await google.read(lock.keyPath);
        final isReal =
            left != null && hex(left['key']! as Uint8List) == hex(lock.key);
        final readable = await thief
            .read(lock.keyPath)
            .then((it) => it, onError: (_) => null);
        if (readable != null) {
          expect(readable['key'], isNot(lock.key), reason: '$writes');
        }
        if (isReal) {
          expect((await google.read(me))!['lock'], lock.id, reason: '$writes');
          final secret = await google.read(lock.path);
          expect(secret!['check'], lock.check, reason: '$writes');
        }
        // Often back to the start, or most of it would be with everything gone.
        if (!isReal && random.nextInt(4) == 0) {
          uid = '${uid}x';
          me = 'users/$uid';
          mine = Phone(host, uid);
          thief = Phone(host, uid);
          google = Phone(host, uid, token: 'owner');
          lock = Lock(uid);
          others
            ..clear()
            ..addAll([Lock(uid), Lock(uid, id: lock.id)]);
          await start();
        }
      }
      expect(turned, greaterThan(100));
    }, timeout: const Timeout(Duration(minutes: 3)));
  });

  group('a forgotten PIN', () {
    final ticket = noise(32);
    late Uint8List seal;
    setUp(() async {
      seal = await sha256(ticket);
      await start();
    });
    List<Write> claim(Phone phone, int n, {Uint8List? given, int count = 0}) =>
        lock.give(phone, n, given ?? ticket, count: count, kind: 'reset');

    test('is replaced after three days, by the phone that asked', () async {
      await setTries(30, 30, ago: const Duration(days: 5));
      final asking = Phone(host, uid);
      await works(asking, [put(lock.resetPath, wish(seal))]);
      expect((await mine.read(lock.resetPath))!['askedAt'], isA<DateTime>());
      await fails('right away', asking, claim(asking, 31, count: 30));
      await wasAgo(
        lock.resetPath,
        'askedAt',
        const Duration(days: 2, hours: 23, minutes: 59),
      );
      await fails('a little early', asking, claim(asking, 31, count: 30));
      await wasAgo(
        lock.resetPath,
        'askedAt',
        const Duration(days: 3, seconds: 1),
      );
      await cannotRead('nothing by itself', asking, lock.keyPath);
      await fails(
        'without the ticket',
        thief,
        claim(thief, 31, given: noise(32), count: 30),
      );
      await fails(
        'with its seal',
        thief,
        claim(thief, 31, given: seal, count: 30),
      );
      await fails('and a wrong count', asking, claim(asking, 31, count: 29));
      // The app was closed since then, and signed in again.
      final later = Phone(host, uid);
      await works(later, claim(later, 31, count: 30));
      await cannotRead('another sign-in', thief, lock.keyPath);
      expect((await later.read(lock.keyPath))!['key'], lock.key);
      final next = Lock(uid, key: lock.key, proof: lock.proof);
      await works(later, await change(lock, next, n: 31));
      expect(await later.read(next.resetPath), isNull);
    });

    test('and not in a quicker way', () async {
      for (final (why, more) in <(String, Fields)>[
        ('long ago', {'askedAt': DateTime.utc(2020)}),
        ('without a name', {'id': 'x'}),
        ('with a seal that is text', {'seal': 'x' * 32}),
        ('with a short seal', {'seal': Uint8List(4)}),
        ('with something else', {'x': 1}),
      ]) {
        await fails('asked $why', thief, [
          put(lock.resetPath, {...wish(seal), ...more}),
        ]);
      }
      await works(mine, [put(lock.resetPath, wish(seal))]);
      await wasAgo(lock.resetPath, 'askedAt', const Duration(days: 4));
      final own = noise(32);
      final ownSeal = await sha256(own);
      await fails('another seal at the old time', thief, [
        put(lock.resetPath, {'seal': ownSeal}, only: ['seal']),
      ]);
      await fails('a time of its own', thief, [
        put(lock.resetPath, {
          ...wish(ownSeal),
          'askedAt': DateTime.now().subtract(const Duration(days: 4)),
        }),
      ]);
      await fails('gone', thief, [gone(lock.resetPath)]);
      await fails('as a PIN', thief, [
        ...lock.give(thief, 1, ticket, kind: 'pin', count: 0),
      ]);
      await works(thief, [put(lock.resetPath, wish(ownSeal))]);
      await fails('asked anew counts anew', thief, claim(thief, 1, given: own));
      await fails('asked and taken in one', thief, [
        put(lock.resetPath, wish(ownSeal)),
        ...claim(thief, 1, given: own),
      ]);
      await fails('more in it', thief, [
        put(lock.resetPath, {...wish(ownSeal), 'x': 1}),
      ]);
      await fails('for a lock that does not count', thief, [
        put(Lock(uid).resetPath, wish(ownSeal)),
      ]);
    });

    test('is stopped by a phone that has the key', () async {
      await works(thief, [put(lock.resetPath, wish(seal))]);
      Write stop(Uint8List value) =>
          put(lock.resetPath, {'stop': value}, only: ['stop']);
      await fails('without a proof', thief, [stop(noise(32))]);
      await fails('with that of another wish', mine, [
        stop(await lock.stop('cdcdcdcdcdcdcdcd')),
      ]);
      await fails('with that of leaving', mine, [stop(await lock.left)]);
      await fails('and something else changed', mine, [
        put(
          lock.resetPath,
          {'stop': await lock.stop('abababababababab'), 'seal': noise(32)},
          only: ['stop', 'seal'],
        ),
      ]);
      await works(mine, [stop(await lock.stop('abababababababab'))]);
      await wasAgo(lock.resetPath, 'askedAt', const Duration(days: 9));
      await fails('taken all the same', thief, claim(thief, 1));
      await fails('the stop taken out', thief, [
        put(lock.resetPath, {}, only: ['stop']),
      ]);
      // Asking again is allowed, and starts from the beginning.
      await works(thief, [put(lock.resetPath, wish(seal, 'efefefefefefefef'))]);
      await fails('taken right after', thief, claim(thief, 1));
    });

    test('is stopped even when the key was just about to be read', () async {
      await works(thief, [put(lock.resetPath, wish(seal))]);
      await wasAgo(lock.resetPath, 'askedAt', const Duration(days: 4));
      await works(thief, claim(thief, 1));
      await works(mine, [
        put(
          lock.resetPath,
          {'stop': await lock.stop('abababababababab')},
          only: ['stop'],
        ),
      ]);
      await cannotRead('after the stop', thief, lock.keyPath);
    });

    test('goes with a new PIN', () async {
      await works(thief, [put(lock.resetPath, wish(seal))]);
      final next = Lock(uid, key: lock.key, proof: lock.proof);
      // Even when the phone forgets to take the wish away.
      final writes = await change(lock, next);
      await works(
        mine,
        writes..removeWhere((it) => '${it['delete']}'.endsWith('reset')),
      );
      await wasAgo(lock.resetPath, 'askedAt', const Duration(days: 4));
      await fails('the old wish', thief, claim(thief, 1));
      await fails(
        'the old wish at the new lock',
        thief,
        next.give(thief, 1, ticket, count: 0, kind: 'reset'),
      );
      await works(mine, [gone(lock.resetPath)]);
    });
  });

  group('refuses', () {
    test('a PIN that is not whole', () async {
      final whole = lock.begin;
      for (var i = 0; i < whole.length; i++) {
        await fails('without part $i', mine, [...whole]..removeAt(i));
      }
      await fails('two steps', mine, [whole.first]);
      for (final (why, account) in <(String, Fields)>[
        ('no format', {...lock.account}..remove('format')),
        ('a later format', {...lock.account, 'format': 3}),
        ('no salt', {...lock.account}..remove('salt')),
        ('a short salt', {...lock.account, 'salt': Uint8List(8)}),
        ('a long salt', {...lock.account, 'salt': Uint8List(1000)}),
        ('too much memory', {...lock.account, 'memory': 262145}),
        ('too much work', {...lock.account, 'passes': 11}),
        ('salt that is text', {...lock.account, 'salt': 'x' * 16}),
        ('memory that is text', {...lock.account, 'memory': '65536'}),
        ('too little memory', {...lock.account, 'memory': 7}),
        ('work that is text', {...lock.account, 'passes': '3'}),
        ('no work', {...lock.account, 'passes': 0}),
        ('a key without a name', {...lock.account, 'key': 'x'}),
        ('five digits', {...lock.account, 'digits': 5}),
        ('digits that are not whole', {...lock.account, 'digits': 4.0}),
        ('a format that is not whole', {...lock.account, 'format': 2.0}),
        ('a box as well', {...lock.account, 'box': Uint8List(300)}),
        ('a proof from nowhere', {...lock.account, 'left': noise(32)}),
        ('a time of its own', {...lock.account, 'savedAt': DateTime.now()}),
        ('another name', {...lock.account, 'lock': 'abc'}),
      ]) {
        await fails(why, mine, [put(me, account), ...lock.parts]);
      }
      for (final (why, writes) in [
        (
          'a count that is not 0',
          [
            lock.putSecret,
            lock.putKey,
            put(lock.triesPath, {'n': 0, 'count': -100, 'at': now}),
          ],
        ),
        (
          'a number that is not 0',
          [
            lock.putSecret,
            lock.putKey,
            put(lock.triesPath, {'n': 5, 'count': 0, 'at': now}),
          ],
        ),
        (
          'a time of its own for the count',
          [
            lock.putSecret,
            lock.putKey,
            put(lock.triesPath, {'n': 0, 'count': 0, 'at': DateTime.utc(2020)}),
          ],
        ),
        (
          'more beside the check',
          [
            put(lock.path, {...lock.secret, 'x': 1}),
            lock.putKey,
            lock.putTries,
          ],
        ),
        (
          'a check that is text',
          [
            put(lock.path, {...lock.secret, 'check': 'x' * 32}),
            lock.putKey,
            lock.putTries,
          ],
        ),
        (
          'more beside the key',
          [
            lock.putSecret,
            put(lock.keyPath, {'key': lock.key, 'x': 1}),
            lock.putTries,
          ],
        ),
        (
          'a key that is text',
          [
            lock.putSecret,
            put(lock.keyPath, {'key': 'x' * 40}),
            lock.putTries,
          ],
        ),
        (
          'a short check',
          [
            put(lock.path, {...lock.secret, 'check': Uint8List(4)}),
            lock.putKey,
            lock.putTries,
          ],
        ),
        (
          'a short proof',
          [
            put(lock.path, {...lock.secret, 'proof': ''}),
            lock.putKey,
            lock.putTries,
          ],
        ),
        (
          'a long key',
          [
            lock.putSecret,
            put(lock.keyPath, {'key': Uint8List(41)}),
            lock.putTries,
          ],
        ),
        (
          'something else',
          [
            ...lock.parts,
            put('${lock.path}/about/note', {'x': 1}),
          ],
        ),
      ]) {
        await fails(why, mine, [put(me, lock.account), ...writes]);
      }
      await start();
      final next = Lock(uid, key: lock.key, proof: lock.proof);
      final [account, ...rest] = await change(lock, next);
      await fails('another key for the backups', mine, [
        put(me, {
          ...next.account,
          'key': 'ffffffffffffffff',
          'left': await lock.left,
        }),
        ...rest,
      ]);
      await works(mine, [account, ...rest]);
    });

    test('a key with another name than in the account', () async {
      for (final (why, before) in [
        ('a new account', <Write>[]),
        ('a password before', [put(me, passwordAccount())]),
      ]) {
        if (before.isNotEmpty) await works(mine, before);
        for (final key in [Uint8List(40), noise(40)]) {
          await fails(why, mine, [
            put(me, lock.account),
            lock.putSecret,
            put(lock.keyPath, {'key': key}),
            lock.putTries,
          ]);
        }
      }
      await start();
    });

    test('to leave the last answer', () async {
      await start();
      final next = Lock(uid, key: lock.key, proof: lock.proof);
      // Another phone answers after this one read the number.
      final late = await change(lock, next);
      final other = Phone(host, uid);
      await works(other, lock.give(other, 1, lock.check));
      await fails('with a new PIN', mine, late);
      await fails('with everything', mine, [gone(me), ...lock.end()]);
      expect((await other.read(lock.keyPath))!['key'], lock.key);
      await works(mine, await change(lock, next, n: 1));
      expect(await google.read(lock.answerPath(1)), isNull);
      await works(mine, lock.end(1), 'where there is nothing');
    });

    test('to leave a part of the old one', () async {
      await start();
      final next = Lock(uid, key: lock.key, proof: lock.proof);
      final [account, secret, key, tries, noLock, noKey, ...] = await change(
        lock,
        next,
      );
      await fails('the old key', mine, [account, secret, key, tries, noLock]);
      await fails('the old check', mine, [account, secret, key, tries, noKey]);
      await works(mine, [account, secret, key, tries, noLock, noKey]);
      // What does not matter can go later.
      await works(mine, lock.end());
    });

    test('somebody else, and other ways of signing in', () async {
      await start();
      final stranger = Phone(host, 'stranger$uid');
      for (final path in [
        me,
        lock.path,
        lock.keyPath,
        lock.triesPath,
        lock.resetPath,
      ]) {
        await cannotRead(path, stranger, path);
        await fails(path, stranger, [gone(path)]);
      }
      await fails('an answer', stranger, lock.give(stranger, 1, lock.check));
      await fails('a wish', stranger, [put(lock.resetPath, wish(noise(32)))]);
      final next = Lock(uid, key: lock.key, proof: lock.proof);
      await fails('with the proof', stranger, await change(lock, next));
      await fails('all of it', stranger, [...oldDelete(me), ...lock.end()]);
      await fails('all of the lock', stranger, [gone(me), ...lock.end()]);
      await works(mine, [put(lock.resetPath, wish(noise(32)))]);
      final [account, secret, key, tries, noLock, noKey, ...rest] =
          await change(lock, next);
      await works(mine, [account, secret, key, tries, noLock, noKey]);
      for (final old in rest) {
        await fails('what is left over', stranger, [old]);
      }
      final word = Lock('word$uid');
      final owner = Phone(host, word.owner);
      await works(owner, [put('users/word$uid', passwordAccount())]);
      await fails('another password', stranger, [
        put('users/word$uid', passwordAccount()),
      ]);
      await fails('a PIN instead', stranger, word.begin);
      final empty = Lock('empty$uid');
      await fails('a place that is empty', stranger, empty.begin);
      await fails('a password there', stranger, [
        put('users/empty$uid', passwordAccount()),
      ]);
      await fails('and nothing to delete', stranger, [gone('users/empty$uid')]);
    });
  });

  group('a step that comes late', () {
    // Refused for what it was made for, not by the rules.
    Future<void> tooLate(String why, Phone phone, List<Write> writes) async =>
        expect(await phone.commit(writes), isIn([400, 409]), reason: why);

    test('puts no PIN in place of a newer password', () async {
      await works(mine, [put(me, passwordAccount())]);
      final late = [
        put(me, lock.account, expected: await mine.asRead(me)),
        ...lock.parts,
      ];
      await works(mine, [put(me, passwordAccount(size: 310))]);
      final password = await mine.read(me);
      await tooLate('a PIN', mine, late);
      await tooLate('a PIN for a new account', mine, [
        put(me, lock.account, expected: {'exists': false}),
        ...lock.parts,
      ]);
      expect(await mine.read(me), password);
      expect(await google.read(lock.keyPath), isNull);
      await works(mine, [
        put(me, lock.account, expected: await mine.asRead(me)),
        ...lock.parts,
      ]);
    });

    test('counts once, however often it is sent', () async {
      await start();
      final late = [
        put(me, {
          ...passwordAccount(),
          'left': await lock.left,
        }, expected: await mine.asRead(me)),
        ...lock.end(),
      ];
      // The reply was lost, and the account still names the lock: this says
      // nothing yet, because the step can be on its way. So it is sent again.
      expect((await mine.read(me))!['lock'], lock.id);
      expect((await mine.read(me))!['format'], 2);
      await works(mine, late);
      expect((await mine.read(me))!['format'], 1);
      final password = await mine.read(me);
      expect(await mine.commit(late), isNot(200));
      expect(await mine.read(me), password);
    });

    test('puts no older PIN or password over a newer one', () async {
      // This phone set a PIN in place of a password, and was closed before the
      // check.
      await works(mine, [put(me, passwordAccount())]);
      await works(mine, lock.begin);
      final asRead = await mine.asRead(me);
      // Another phone sets its own meanwhile.
      final newer = Lock(uid, key: lock.key, proof: lock.proof);
      final other = Phone(host, uid);
      await works(other, await change(lock, newer));

      expect(await mine.read(lock.triesPath), isNull);
      await fails('the check', mine, lock.give(mine, 1, lock.check));
      final again = Lock(uid, key: lock.key, proof: lock.proof);
      for (final (why, account) in [
        ('the PIN again', again.account),
        ('the old password', passwordAccount()),
      ]) {
        for (final from in [lock, newer]) {
          expect(
            await mine.commit([
              put(me, {...account, 'left': await from.left}, expected: asRead),
              if (account['format'] == 2) ...again.parts,
              ...from.end(),
            ]),
            isNot(200),
            reason: why,
          );
        }
      }
      expect((await mine.read(me))!['lock'], newer.id);
      await works(other, newer.give(other, 1, newer.check));
      expect((await other.read(newer.keyPath))!['key'], lock.key);
    });

    test('ends no wish that another phone waits for', () async {
      await start();
      final ticket = noise(32);
      final none = await mine.asRead(lock.resetPath);
      final first = put(
        lock.resetPath,
        wish(await sha256(ticket)),
        expected: none,
      );
      await works(mine, [first]);
      await wasAgo(lock.resetPath, 'askedAt', const Duration(days: 4));
      await tooLate('the same once more', mine, [first]);
      await tooLate('that of another phone', thief, [
        put(lock.resetPath, wish(noise(32)), expected: none),
      ]);
      await works(mine, [
        ...lock.give(mine, 1, ticket, count: 0, kind: 'reset'),
      ]);
      expect((await mine.read(lock.keyPath))!['key'], lock.key);
    });
  });

  test('a new PIN that does not open is set once more', () async {
    await start();
    // Something went wrong with the check of this one.
    final broken = Lock(uid, key: lock.key, proof: lock.proof);
    await works(mine, await change(lock, broken));
    final chosen = noise(32);
    await works(mine, broken.give(mine, 1, chosen));
    await cannotRead('the chosen PIN', mine, broken.keyPath);
    await fails('back to the old one', mine, [
      put(me, {...lock.account, 'left': await broken.left}),
      ...broken.end(1),
    ]);
    final again = Lock(uid, key: lock.key, proof: lock.proof, check: chosen);
    await works(mine, await change(broken, again, n: 1));
    await works(mine, again.give(mine, 1, chosen));
    expect((await mine.read(again.keyPath))!['key'], lock.key);
  });

  test('an answer that got lost can be that of another phone', () async {
    await start();
    // What this phone sent as number 1 never arrived.
    final other = Phone(host, uid);
    await works(other, lock.give(other, 1, lock.check));
    expect((await mine.read(lock.triesPath))!['n'], 1);
    // So this does not say that its PIN is wrong.
    await cannotRead('for this phone', mine, lock.keyPath);
    await works(other, lock.close(2));
    await works(mine, lock.give(mine, 3, lock.check, count: 1));
    expect((await mine.read(lock.keyPath))!['key'], lock.key);
  });

  group('a lock that somebody else put over the password', () {
    late Lock foreign;
    final ticket = noise(32);
    setUp(() async {
      await works(mine, [put(me, passwordAccount())]);
      await works(mine, oldBackup(me, 0));
      // The right name, but another key and a proof nobody else has.
      foreign = Lock(uid);
      await works(thief, foreign.begin);
      await works(thief, foreign.give(thief, 1, foreign.check));
    });

    test('is taken away by a phone with the key', () async {
      final slot = await mine.read('$me/slots/0');
      await fails('in one step', mine, [
        put(me, {...lock.account, 'left': await lock.left}),
        ...lock.parts,
        ...foreign.end(1),
      ]);
      await works(thief, [put(foreign.resetPath, wish(await sha256(ticket)))]);
      await fails('stopping its wish', mine, [
        put(
          foreign.resetPath,
          {'stop': await lock.stop('abababababababab')},
          only: ['stop'],
        ),
      ]);

      await works(mine, [gone(me), ...foreign.end(1)]);
      for (final path in [
        me,
        foreign.path,
        foreign.keyPath,
        foreign.triesPath,
        foreign.resetPath,
        foreign.answerPath(1),
      ]) {
        expect(await google.read(path), isNull, reason: path);
      }
      await works(mine, [
        put(me, lock.account, expected: {'exists': false}),
        ...lock.parts,
      ]);
      expect(await mine.read('$me/slots/0'), slot);
      await works(mine, oldBackup(me, 1));
      await works(mine, lock.give(mine, 1, lock.check));
      expect((await mine.read(lock.keyPath))!['key'], lock.key);
    });

    test('and a password can take its place as well', () async {
      await works(mine, [gone(me), ...foreign.end(1)]);
      await works(mine, [
        put(me, passwordAccount(), expected: {'exists': false}),
      ]);
      expect(await mine.read('$me/slots/0'), isNotNull);
      await works(mine, [put(me, passwordAccount(size: 310))]);
    });
  });

  group('two phones at once', () {
    test('with a new PIN: one of them counts', () async {
      await start();
      final both = [
        for (var i = 0; i < 2; i++) Lock(uid, key: lock.key, proof: lock.proof),
      ];
      final done = await Future.wait([
        for (final next in both)
          change(lock, next).then((writes) => mine.commit(writes)),
      ]);
      expect(done.where((status) => status == 200), hasLength(1));
      final counts = both.singleWhere((one) => done[both.indexOf(one)] == 200);
      expect((await mine.read(me))!['lock'], counts.id);
      expect(await google.read(counts.keyPath), isNotNull);
    });
  });

  group('while the rules of 1.7.0 are in force', () {
    Future<void> publish(String file) async {
      final request = await Phone.client.putUrl(
        Uri.parse('http://$host/emulator/v1/projects/$project:securityRules'),
      );
      request.write(
        jsonEncode({
          'rules': {
            'files': [
              {
                'name': 'firestore.rules',
                'content': File(file).readAsStringSync(),
              },
            ],
          },
        }),
      );
      final reply = await request.close();
      expect(reply.statusCode, 200, reason: await utf8.decodeStream(reply));
    }

    tearDown(() => publish('firebase/firestore.rules'));

    test('the app can tell, and nothing changes', () async {
      final probe = '$me/locks/0000000000000000/about/tries';
      expect(await mine.read(probe), isNull, reason: 'the new rules');
      await works(mine, [put(me, passwordAccount())]);
      await works(mine, oldBackup(me, 0));

      await publish('tool/firestore_1_7_0.rules');
      await cannotRead('the old rules', mine, probe);
      final before = await google.read(me);
      await fails('a PIN', mine, lock.begin);
      expect(await google.read(me), before);
      expect(await google.read(lock.path), isNull);
      expect(await google.read(lock.keyPath), isNull);
      await works(mine, oldBackup(me, 1));
    });
  });
}
