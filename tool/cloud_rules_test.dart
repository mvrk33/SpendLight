/// Tries the rules of the database against Google's own Firestore emulator,
/// with the real backup code. Needs the Firebase tools and Java, no account:
///
///     cd firebase
///     firebase emulators:exec --only firestore --project demo-spendlight \
///       "cd .. && flutter test tool/cloud_rules_test.dart"
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/backup/cloud/cloud_api.dart';
import 'package:spendlight/data/backup/cloud/cloud_backup.dart';
import 'package:spendlight/data/backup/cloud/cloud_config.dart';
import 'package:spendlight/data/backup/sealed_box.dart';
import 'package:spendlight/data/backup/snapshot.dart';

import '../test/data/cloud/fake_google.dart';
import '../test/data/memory_key_vault.dart';

const password = 'seven quiet lamps';
const project = 'demo-spendlight';

/// The emulator takes tokens that nobody has signed.
String token(String uid, {String provider = 'google.com'}) {
  String part(Object value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
  final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
  return '${part({'alg': 'none', 'typ': 'JWT'})}.${part({
    'iss': 'https://securetoken.google.com/$project',
    'aud': project,
    'sub': uid,
    'user_id': uid,
    'iat': now,
    'exp': now + 3600,
    'auth_time': now,
    'firebase': {'sign_in_provider': provider, 'identities': <String, Object>{}},
  })}.';
}

void main() {
  final host = Platform.environment['FIRESTORE_EMULATOR_HOST'];
  if (host == null) {
    test('rules', () {}, skip: 'The Firestore emulator is not running');
    return;
  }
  late FakeGoogle google;
  late CloudConfig config;
  var people = 0;
  late String me;

  setUp(() async {
    google = await FakeGoogle.start();
    google
      ..firestore = 'http://$host'
      ..tokenFor = token;
    config = CloudConfig(
      projectId: project,
      apiKey: 'key',
      webClientId: 'web',
      auth: google.config.auth,
      token: google.config.token,
      firestore: 'http://$host',
    );
    me = 'person${DateTime.now().microsecondsSinceEpoch}n${people++}';
  });
  tearDown(() => google.stop());

  CloudBackup phone() => CloudBackup(
    config,
    MemoryKeyVault(),
    cost: const PasswordCost(memoryKib: 64, passes: 1),
  );
  Snapshot snapshot(int size) => Snapshot(
    schema: 8,
    createdAt: DateTime.utc(2027),
    tables: {
      'entries': [
        {'id': 'a', 'deleted_at': null, 'note': base64Encode(Noise.of(size))},
      ],
    },
  );

  test('the app can do everything it needs', () async {
    final a = phone();
    expect(await a.signIn(me), isFalse);
    expect(await a.create(password), isTrue);
    // Several pieces, then fewer, in every place and once around.
    for (final size in [2000000, 10, 2000000, 10, 10, 1000000]) {
      await a.save(snapshot(size));
    }
    await a.changePassword('another long password');
    final b = phone();
    expect(await b.signIn(me), isTrue);
    await b.unlock('another long password');
    final copies = await b.list();
    expect(copies, hasLength(4));
    for (final copy in copies) {
      await b.load(copy);
    }
    await b.deleteEverything();
    expect(await a.hasPassword(), isFalse);
  }, timeout: const Timeout(Duration(minutes: 2)));

  test('everything can be deleted, also where there is nothing', () async {
    final a = phone();
    await a.signIn(me);
    await a.create(password);
    // One place of four, and one piece of eight.
    await a.save(snapshot(10));
    await a.deleteEverything();
    final b = phone();
    expect(await b.signIn(me), isFalse);
    // No place at all.
    await b.create(password);
    expect(await b.list(), isEmpty);
    await b.deleteEverything();
    final api = CloudApi(config);
    addTearDown(api.close);
    final left = await api.read(await api.signIn(me), [
      'users/$me',
      for (var slot = 0; slot < 4; slot++) ...[
        'users/$me/slots/$slot',
        for (var part = 0; part < 8; part++)
          'users/$me/slots/$slot/parts/$part',
      ],
    ]);
    expect(left, hasLength(37));
    expect(left.where((record) => record.exists), isEmpty);
  });

  test('two phones that start at once end with one key', () async {
    final phones = [phone(), phone()];
    for (final phone in phones) {
      await phone.signIn(me);
    }
    final made = await Future.wait([
      for (final phone in phones) phone.create(password),
    ]);
    expect(made.where((isFirst) => isFirst), hasLength(1));
  });

  group('refuses', () {
    late CloudApi api;
    late CloudSession session;
    const key = '0123456789abcdef';
    Map<String, Object> account({String key = key}) => {
      'format': 1,
      'key': key,
      'box': Uint8List(300),
      'savedAt': serverTime,
    };
    Map<String, Object> slot({String key = key, int parts = 1}) => {
      'id': 'aaaaaaaaaaaaaaaa',
      'key': key,
      'parts': parts,
      'size': 100,
      'about': Uint8List(200),
      'savedAt': serverTime,
    };
    Map<String, Object> part({int size = 100, String? id}) => {
      'id': id ?? 'aaaaaaaaaaaaaaaa',
      'data': Uint8List(size),
    };

    setUp(() async {
      api = CloudApi(config);
      session = await api.signIn(me);
      await api.commit(session, [CloudWrite.set('users/$me', account())]);
    });
    tearDown(() => api.close());

    Future<void> works(List<CloudWrite> writes) => api.commit(session, writes);
    Future<void> fails(String why, List<CloudWrite> writes) => expectLater(
      api.commit(session, writes),
      throwsA(
        isA<CloudException>().having(
          (e) => e.problem,
          'problem',
          CloudProblem.refused,
        ),
      ),
      reason: why,
    );

    test('what the app would never write', () async {
      final path = 'users/$me/slots/0';
      final whole = CloudWrite.set(path, slot());
      final piece = CloudWrite.set('$path/parts/0', part());
      await works([whole, piece]);

      await fails('another key', [
        CloudWrite.set('users/$me', account(key: 'ffffffffffffffff')),
      ]);
      await fails('more in the account', [
        CloudWrite.set('users/$me', {...account(), 'note': 'x'}),
      ]);
      await fails('less in the account', [
        CloudWrite.set('users/$me', account()..remove('box')),
      ]);
      await fails('a time of its own', [
        CloudWrite.set('users/$me', {...account(), 'savedAt': 'now'}),
      ]);
      await fails('a large account', [
        CloudWrite.set('users/$me', {...account(), 'box': Uint8List(3000)}),
      ]);
      await fails('a fifth place', [
        CloudWrite.set('users/$me/slots/4', slot()),
      ]);
      await fails('a backup with another key', [
        CloudWrite.set(path, slot(key: 'ffffffffffffffff')),
      ]);
      await fails('a backup in nine pieces', [
        CloudWrite.set(path, slot(parts: 9)),
      ]);
      await fails('a ninth piece', [
        whole,
        CloudWrite.set('$path/parts/8', part()),
      ]);
      await fails('a piece that does not belong', [
        CloudWrite.set('$path/parts/0', part(id: 'bbbbbbbbbbbbbbbb')),
      ]);
      await fails('a piece too many', [
        CloudWrite.set('$path/parts/1', part()),
      ]);
      await fails('a piece that is too large', [
        whole,
        CloudWrite.set('$path/parts/0', part(size: 921601)),
      ]);
      await fails('a piece without a backup', [
        CloudWrite.set('users/$me/slots/1/parts/0', part()),
      ]);
      await fails('another folder', [
        CloudWrite.set('users/$me/other/0', part()),
      ]);
      await fails('another collection', [CloudWrite.set('notes/$me', part())]);
      await works([
        CloudWrite.set(path, slot()),
        CloudWrite.set('$path/parts/0', part(size: 921600)),
      ]);
    });

    test('somebody else, and other ways of signing in', () async {
      final other = CloudApi(config);
      addTearDown(other.close);
      final paths = ['users/$me', 'users/$me/slots/0'];
      Matcher refused = throwsA(isA<CloudException>());
      final stranger = await other.signIn('stranger');
      await expectLater(other.read(stranger, paths), refused);
      await expectLater(
        other.commit(stranger, [CloudWrite.delete(paths.first)]),
        refused,
      );
      google.tokenFor = (uid) => token(uid, provider: 'anonymous');
      final anonymous = await other.signIn(me);
      await expectLater(other.read(anonymous, paths), refused);
      expect((await api.read(session, paths)).first.exists, isTrue);
    });

    test('looking through everybody', () async {
      final client = HttpClient();
      addTearDown(client.close);
      for (final (name, signedIn) in [('own', true), ('nobody', false)]) {
        final request = await client.getUrl(
          Uri.parse(
            'http://$host/v1/projects/$project/databases/(default)/documents/users',
          ),
        );
        if (signedIn) {
          request.headers.set('authorization', 'Bearer ${token(me)}');
        }
        final response = await request.close();
        await response.drain<void>();
        expect(response.statusCode, 403, reason: name);
      }
    });
  });
}

/// Data that hardly gets smaller.
abstract final class Noise {
  static Uint8List of(int size) {
    var state = 12345;
    return Uint8List.fromList([
      for (var i = 0; i < size; i++)
        (state = (state * 1103515245 + 12345) & 0x7fffffff) >> 16 & 0xff,
    ]);
  }
}
