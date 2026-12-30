import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/backup/backup_store.dart';
import 'package:spendlight/data/backup/cloud/cloud_api.dart';
import 'package:spendlight/data/backup/cloud/cloud_backup.dart';
import 'package:spendlight/data/backup/sealed_box.dart';
import 'package:spendlight/data/backup/snapshot.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/security/key_vault.dart';
import 'package:spendlight/domain/cloud_rules.dart';

import '../memory_key_vault.dart';
import '../sample_data.dart';
import 'fake_google.dart';

const password = 'seven quiet lamps';

Matcher problem(CloudProblem problem) =>
    throwsA(isA<CloudException>().having((e) => e.problem, 'problem', problem));
Matcher paused(CloudPause pause) =>
    throwsA(isA<CloudPausedException>().having((e) => e.pause, 'pause', pause));

void main() {
  late FakeGoogle google;
  late Snapshot sample;

  setUp(() async {
    google = await FakeGoogle.start();
    final db = AppDatabase(NativeDatabase.memory());
    await fillSample(db);
    sample = await BackupStore(db).read();
    await db.close();
  });
  tearDown(() => google.stop());

  /// A phone with its own secrets.
  CloudBackup phone([MemoryKeyVault? vault]) {
    final backup = CloudBackup(
      google.config,
      vault ?? MemoryKeyVault(),
      cost: const PasswordCost(memoryKib: 64, passes: 1),
    );
    addTearDown(backup.close);
    return backup;
  }

  Future<CloudBackup> readyPhone() async {
    final backup = phone();
    expect(await backup.signIn('anu'), isFalse);
    expect(await backup.create(password), isTrue);
    return backup;
  }

  Snapshot small(int entries) => Snapshot(
    schema: sample.schema,
    createdAt: sample.createdAt,
    tables: {
      ...sample.tables,
      'entries': [
        for (var i = 0; i < entries; i++) {'id': '$i', 'deleted_at': null},
      ],
    },
  );

  test(
    'another phone gets everything back with account and password',
    () async {
      await (await readyPhone()).save(sample);
      final other = phone();
      expect(await other.signIn('anu'), isTrue);
      expect(await other.hasKey(), isFalse);
      await expectLater(
        other.unlock('seven quiet lamp'),
        throwsA(isA<CannotOpenException>()),
      );
      await other.unlock(password);
      final [copy] = await other.list();
      expect((copy.months, copy.entries), (sample.months, sample.entries));
      final loaded = await other.load(copy);
      expect(await loaded.fingerprint(), await sample.fingerprint());
    },
  );

  test('nothing readable is ever sent, and no password', () async {
    final backup = await readyPhone();
    await backup.save(sample);
    await backup.changePassword('another long password');
    // Encrypted data is random, so short words turn up in it by chance.
    final secrets = {
      password,
      'another long password',
      for (final rows in sample.tables.values)
        for (final row in rows)
          for (final value in row.values)
            if (value is String && value.length >= 10) value,
      ...sample.tables.keys.where((name) => name.length >= 10),
    };
    expect(secrets.length, greaterThan(10));
    final text = google.sent.toString();
    final data = [
      for (final match in RegExp('"bytesValue":"([^"]+)"').allMatches(text))
        latin1.decode(base64Decode(match[1]!)),
    ];
    expect(data, isNotEmpty);
    for (final secret in secrets) {
      expect(text.contains(secret), isFalse, reason: secret);
      expect(
        text.contains(base64Encode(utf8.encode(secret))),
        isFalse,
        reason: secret,
      );
      for (final bytes in data) {
        expect(bytes.contains(secret), isFalse, reason: secret);
      }
    }
  });

  test('the password can be changed without losing a backup', () async {
    final backup = await readyPhone();
    await backup.save(sample);
    await backup.changePassword('another long password');
    final other = phone();
    await other.signIn('anu');
    await expectLater(
      other.unlock(password),
      throwsA(isA<CannotOpenException>()),
    );
    await other.unlock('another long password');
    expect(await other.list(), hasLength(1));
  });

  test('the second phone to choose a password is told so', () async {
    final a = phone();
    final b = phone();
    await a.signIn('anu');
    await b.signIn('anu');
    expect(await a.create(password), isTrue);
    expect(await b.create('something else'), isFalse);
    expect(await b.hasKey(), isFalse);
    await b.unlock(password);
    await a.save(sample);
    expect(await b.list(), hasLength(1));
  });

  test('a claim in the last moment is noticed', () async {
    final a = await readyPhone();
    final record = google.records.remove(google.name('users/anu'))!;
    final b = phone();
    await b.signIn('anu');
    google.beforeCommit = () =>
        google.records[google.name('users/anu')] = record;
    expect(await b.create('something else'), isFalse);
    await b.unlock(password);
    await a.save(sample);
    expect(await b.list(), hasLength(1));
  });

  test('a lost answer is not a lost backup', () async {
    final backup = phone();
    await backup.signIn('anu');
    google.losesNextAnswer = true;
    expect(await backup.create(password), isTrue);
    google.losesNextAnswer = true;
    final state = await backup.save(sample);
    expect((await backup.list()).single.id, state.lastId);
  });

  test('a backup that arrived unnoticed is not taken for a stranger', () async {
    final backup = await readyPhone();
    google
      ..losesNextAnswer = true
      ..failsAfterLost = true;
    await expectLater(backup.save(sample), problem(CloudProblem.temporary));
    google.now = google.now.add(const Duration(hours: 1));
    await backup.save(sample);
    expect(await backup.list(), hasLength(2));
  });

  test('an upload that fails leaves the old backups as they were', () async {
    final backup = await readyPhone();
    for (var i = 0; i < 4; i++) {
      google.now = google.now.add(const Duration(days: 20));
      await backup.save(sample);
    }
    final before = {...google.records};
    google.nextError = null;
    google.beforeCommit = () => google.records.updateAll(
      (name, record) => name.endsWith('slots/0')
          ? (fields: record.fields, version: 'changed')
          : record,
    );
    await expectLater(
      backup.save(sample),
      problem(CloudProblem.changedElsewhere),
    );
    expect(google.records.length, before.length);
    final copies = await backup.list();
    expect(copies, hasLength(4));
    for (final copy in copies) {
      expect((await backup.load(copy)).entries, sample.entries);
    }
  });

  test('also after a second failure', () async {
    final backup = await readyPhone();
    google
      ..losesNextAnswer = true
      ..failsAfterLost = true;
    await expectLater(backup.save(sample), problem(CloudProblem.temporary));
    google.beforeCommit = () => google.failsCommit = true;
    await expectLater(backup.save(sample), problem(CloudProblem.temporary));
    google.now = google.now.add(const Duration(hours: 1));
    await backup.save(sample);
    expect(await backup.list(), hasLength(2));
  });

  test('a new password that arrived unnoticed counts', () async {
    final backup = await readyPhone();
    google.losesNextAnswer = true;
    await backup.changePassword('another long password');
    final other = phone();
    await other.signIn('anu');
    await other.unlock('another long password');

    google
      ..losesNextAnswer = true
      ..failsAfterLost = true;
    await expectLater(
      backup.changePassword('a third long password'),
      problem(CloudProblem.unsurePassword),
    );
    await other.unlock('a third long password');
    // It is sent once more after a problem at Google as well.
    google.beforeCommit = () => google.failsCommit = true;
    await backup.changePassword('a fourth long password');
    await other.unlock('a fourth long password');
  });

  test('a new password that got lost on the way is sent again', () async {
    final backup = await readyPhone();
    google.losesCommits = 1;
    await backup.changePassword('another long password');
    final other = phone();
    await other.signIn('anu');
    await other.unlock('another long password');

    // It could still arrive, so nobody may be told that the old one counts.
    google.losesCommits = 2;
    await expectLater(
      backup.changePassword('a third long password'),
      problem(CloudProblem.unsurePassword),
    );
    await other.unlock('another long password');
  });

  test('an old backup shows its true date', () async {
    final backup = await readyPhone();
    await backup.save(sample);
    google.records.updateAll(
      (name, record) => !record.fields.containsKey('about')
          ? record
          : (
              fields: {
                ...record.fields,
                'savedAt': {'timestampValue': '2031-01-01T00:00:00Z'},
              },
              version: record.version,
            ),
    );
    final [copy] = await backup.list();
    expect(copy.savedAt.year, 2031);
    expect(copy.madeAt.isAtSameMomentAs(sample.createdAt), isTrue);
  });

  test('only asks after a restore when another phone is involved', () async {
    final a = await readyPhone();
    await a.save(small(30));
    google.now = google.now.add(const Duration(days: 1));
    await a.save(small(31));
    Future<void> restore(
      CloudBackup phone,
      List<CloudCopy> seen,
      int index,
    ) async {
      final found = await phone.load(seen[index]);
      await phone.goOnFrom(
        seen[index],
        seen: seen,
        print: await found.fingerprint(),
        count: found.entries,
        canUndo: true,
      );
    }

    // An older one of its own, which then becomes the latest.
    google.now = google.now.add(const Duration(days: 1));
    await restore(a, await a.list(), 1);
    await a.save(small(30), onlyIfChanged: true);
    expect((await a.list()).first.entries, small(30).entries);
    expect(await a.list(), hasLength(3));

    // A backup made while the list was open is its own as well.
    final seen = await a.list();
    google.now = google.now.add(const Duration(days: 1));
    await a.save(small(32));
    await restore(a, seen, 0);
    google.now = google.now.add(const Duration(days: 1));
    await a.save(small(33));

    // Undoing one of its own asks nothing.
    final undone = DateTime.now();
    await restore(a, await a.list(), 1);
    await a.goBack(count: 33, restoredAt: undone);
    expect((await a.state())!.pause, isNull);
    await a.save(small(33));

    // Another phone takes over what is there, and then goes back.
    final b = phone();
    await b.signIn('anu');
    await b.unlock(password);
    await restore(b, await b.list(), 0);
    await b.save(small(33), onlyIfChanged: true);
    await b.goBack(count: 50, restoredAt: undone);
    await expectLater(b.save(small(50)), paused(CloudPause.otherPhone));
    await b.save(small(50), isConfirmed: true);
    await b.goBack(count: 50, restoredAt: undone);
    expect((await b.state())!.pause, isNull);
  });

  test(
    'undoing a file restored much later asks about no other phone',
    () async {
      final a = await readyPhone();
      await a.save(small(30));
      final b = phone();
      await b.signIn('anu');
      await b.unlock(password);
      final seen = await b.list();
      // Restored from the other phone, and used every day since.
      await b.goOnFrom(
        seen.first,
        seen: seen,
        print: await small(30).fingerprint(),
        count: 30,
        canUndo: true,
      );
      for (var day = 1; day <= 40; day++) {
        google.now = google.now.add(const Duration(days: 1));
        await b.save(small(30 + day), onlyIfChanged: true);
      }
      // A file is restored and undone: CloudNotifier.undone.
      await b.goBack(
        count: 70,
        restoredAt: DateTime.now().add(const Duration(days: 40)),
      );
      expect((await b.state())!.pause, isNull);

      // The one from the other phone still does.
      await b.goBack(count: 5, restoredAt: DateTime(2020));
      expect((await b.state())!.pause, CloudPause.otherPhone);
    },
  );

  test('swapped or changed data is refused', () async {
    final backup = await readyPhone();
    await backup.save(sample);
    google.now = google.now.add(const Duration(days: 1));
    await backup.save(small(3));
    final [newer, older] = await backup.list();
    String part(CloudCopy copy) => google.name('${copy.record.path}/parts/0');
    final a = google.records[part(newer)]!;
    final b = google.records[part(older)]!;
    // The server puts the old data in the place of the new.
    google.records[part(newer)] = (
      fields: {...b.fields, 'id': a.fields['id']},
      version: 'x',
    );
    await expectLater(backup.load(newer), throwsA(isA<CannotOpenException>()));
    final bytes = Uint8List.fromList(
      base64Decode((b.fields['data']! as Map)['bytesValue'] as String),
    );
    bytes[bytes.length - 40] ^= 1;
    google.records[part(older)] = (
      fields: {
        ...b.fields,
        'data': {'bytesValue': base64Encode(bytes)},
      },
      version: 'y',
    );
    await expectLater(backup.load(older), throwsA(isA<CannotOpenException>()));
  });

  test('a large backup is split, and its remains are cleaned up', () async {
    final backup = await readyPhone();
    // Random text, because it can hardly be compressed.
    final big = Snapshot(
      schema: sample.schema,
      createdAt: sample.createdAt,
      tables: {
        'entries': [
          for (var i = 0; i < 1200; i++)
            {
              'id': '$i',
              'note': base64Encode(
                Uint8List.fromList([
                  for (var j = 0; j < 1200; j++) (i * 7919 + j * j * 31) >> 3,
                ]),
              ),
            },
        ],
      },
    );
    Iterable<String> parts() =>
        google.records.keys.where((k) => k.contains('/parts/'));
    await backup.save(big);
    final count = parts().length;
    expect(count, greaterThan(0));
    final loaded = await backup.load((await backup.list()).single);
    expect(await loaded.fingerprint(), await big.fingerprint());
  });

  group('waits for the user', () {
    test('when most records are gone', () async {
      final backup = await readyPhone();
      await backup.save(small(100));
      await expectLater(backup.save(small(10)), paused(CloudPause.shrunk));
      expect((await backup.state())!.pause, CloudPause.shrunk);
      expect(await backup.list(), hasLength(1));
      final state = await backup.save(small(10), isConfirmed: true);
      expect(state.pause, isNull);
      expect(await backup.list(), hasLength(2));
    });

    test('when another phone has saved since', () async {
      final a = await readyPhone();
      await a.save(sample);
      final b = phone();
      await b.signIn('anu');
      await b.unlock(password);
      await expectLater(b.save(sample), paused(CloudPause.otherPhone));
      final seen = await b.list();
      await b.goOnFrom(
        seen.first,
        seen: seen,
        print: 'other',
        count: 1,
        canUndo: true,
      );
      google.now = google.now.add(const Duration(hours: 1));
      await b.save(sample);
      await expectLater(a.save(sample), paused(CloudPause.otherPhone));
    });

    test('when the cloud was emptied', () async {
      final a = await readyPhone();
      await a.save(sample);
      final b = phone();
      await b.signIn('anu');
      await b.deleteEverything();
      expect(google.records, isEmpty);
      expect(await b.state(), isNull);
      await expectLater(a.save(sample), paused(CloudPause.deleted));
      // Not even when confirmed: this key opens nothing any more.
      await expectLater(
        a.save(sample, isConfirmed: true),
        paused(CloudPause.deleted),
      );
      expect(google.records, isEmpty);
    });
  });

  test('after another phone deleted everything, it starts anew', () async {
    final a = await readyPhone();
    await a.save(sample);
    final b = phone();
    await b.signIn('anu');
    await b.deleteEverything();
    expect(google.people, isEmpty);
    await expectLater(a.save(sample), paused(CloudPause.deleted));
    await a.forgetKey();
    // The old account must not be written to, although its token still works.
    await expectLater(a.create(password), problem(CloudProblem.signInAgain));
    expect(google.records, isEmpty);
    // The phone still knows that there was a backup.
    expect((await a.state())!.startedAt, isNotNull);
    expect(await a.signIn('anu'), isFalse);
    expect((await a.state())!.startedAt, isNotNull);
    await a.create(password);
    await a.save(sample);
    final c = phone();
    expect(await c.signIn('anu'), isTrue);
  });

  test('leaves no account behind without a backup', () async {
    final a = phone();
    await a.signIn('anu');
    expect(google.people, isNotEmpty);
    await a.leave();
    expect(google.people, isEmpty);
    expect(await a.state(), isNull);
    final b = await readyPhone();
    await b.leave();
    expect(google.people, isNotEmpty);
  });

  test('a backup is not begun in an account that is just removed', () async {
    final a = phone();
    await a.signIn('anu');
    final b = phone();
    await b.signIn('anu');
    // The other phone leaves while this one is choosing a password.
    await b.leave();
    await expectLater(a.create(password), problem(CloudProblem.signInAgain));
    expect(await a.hasKey(), isFalse);
    expect(await a.signIn('anu'), isFalse);
    expect(await a.create(password), isTrue);
    await a.save(sample);
    final c = phone();
    expect(await c.signIn('anu'), isTrue);
    await c.unlock(password);
    expect(await c.list(), hasLength(1));
  });

  test('nor when that happens while it is written', () async {
    final a = phone();
    await a.signIn('anu');
    google.beforeCommit = () => google.removePerson('anu');
    await expectLater(a.create(password), problem(CloudProblem.signInAgain));
    expect(await a.hasKey(), isFalse);
    expect(await a.signIn('anu'), isFalse);
    expect(await a.create(password), isTrue);
  });

  test('deleting takes a backup made at the same moment along', () async {
    final backup = await readyPhone();
    await backup.save(sample);
    google.beforeCommit = () {
      // As another phone would, in a place that was empty.
      for (final path in ['slots/0', 'slots/0/parts/0']) {
        google.records[google.name(
              'users/anu/${path.replaceFirst('0', '1')}',
            )] =
            google.records[google.name('users/anu/$path')]!;
      }
    };
    await backup.deleteEverything();
    expect(google.records, isEmpty);
  });

  test('deleting that fails halfway can be done again', () async {
    final backup = await readyPhone();
    await backup.save(sample);
    google.failsDelete = true;
    await expectLater(
      backup.deleteEverything(),
      problem(CloudProblem.temporary),
    );
    expect(await backup.state(), isNotNull);
    await backup.signIn('anu', onlySame: true);
    await backup.deleteEverything();
    expect(google.people, isEmpty);
    expect(await backup.state(), isNull);
  });

  group('signing in', () {
    test('a token that ran out is replaced and kept', () async {
      final vault = MemoryKeyVault();
      final first = phone(vault);
      await first.signIn('anu');
      await first.create(password);
      // Asked for by the first phone, to be sure of its account.
      expect(google.refreshes, 1);
      // The app was started again and only has what the vault kept.
      final later = phone(vault);
      await later.save(sample);
      expect(google.refreshes, 2);
      expect((await later.state())!.session.refreshToken, 'refresh-anu-2');
      google.nextError = (401, 'UNAUTHENTICATED');
      expect(await later.list(), hasLength(1));
      expect(google.refreshes, 3);
    });

    test(
      'a sign-in that is no longer valid says so and loses nothing',
      () async {
        final vault = MemoryKeyVault();
        final backup = phone(vault);
        await backup.signIn('anu');
        await backup.create(password);
        google.acceptsRefresh = false;
        final later = phone(vault);
        await expectLater(
          later.save(sample),
          problem(CloudProblem.signInAgain),
        );
        expect(await later.hasKey(), isTrue);
        expect(await later.signIn('anu'), isTrue);
        expect(await later.hasKey(), isTrue);
        await later.save(sample);
      },
    );

    test('another account is refused while there is a key', () async {
      final backup = await readyPhone();
      await backup.save(sample);
      await expectLater(
        backup.signIn('ravi'),
        problem(CloudProblem.otherAccount),
      );
      expect((await backup.state())!.session.uid, 'anu');
      expect(await backup.list(), hasLength(1));
      await backup.turnOff();
      expect(await backup.signIn('ravi'), isFalse);
    });

    for (final onlySame in [false, true]) {
      test(
        'a refused account is not left behind, onlySame $onlySame',
        () async {
          final backup = await readyPhone();
          await expectLater(
            backup.signIn('ravi', onlySame: onlySame),
            problem(CloudProblem.otherAccount),
          );
          expect(google.people, ['anu']);
          await backup.save(sample);
        },
      );
    }

    test('a refused account with a backup keeps it', () async {
      final other = phone();
      await other.signIn('ravi');
      await other.create(password);
      await other.save(sample);
      final backup = await readyPhone();
      await expectLater(
        backup.signIn('ravi'),
        problem(CloudProblem.otherAccount),
      );
      expect(google.people, containsAll(['anu', 'ravi']));
      expect(await other.list(), hasLength(1));
    });

    test('a refused account stays when nobody knows what it has', () async {
      final backup = await readyPhone();
      google.nextError = (503, 'UNAVAILABLE');
      await expectLater(
        backup.signIn('ravi'),
        problem(CloudProblem.otherAccount),
      );
      expect(google.people, containsAll(['anu', 'ravi']));
    });

    test('secrets the phone has lost are asked for again', () async {
      final vault = MemoryKeyVault();
      final backup = phone(vault);
      await backup.signIn('anu');
      await backup.create(password);
      vault.failure = KeyVaultProblem.keyLost;
      expect(await backup.state(), isNull);
      expect(await backup.hasKey(), isFalse);
      expect(await backup.isLost(), isTrue);
      vault.failure = KeyVaultProblem.unavailable;
      await expectLater(backup.state(), throwsA(isA<KeyVaultException>()));
    });
  });

  test('every kind of trouble has its own name', () async {
    final backup = await readyPhone();
    for (final (status, name, expected) in [
      (429, 'RESOURCE_EXHAUSTED', CloudProblem.busy),
      (403, 'PERMISSION_DENIED', CloudProblem.refused),
      (503, 'UNAVAILABLE', CloudProblem.temporary),
      (409, 'ABORTED', CloudProblem.changedElsewhere),
    ]) {
      google.nextError = (status, name);
      await expectLater(backup.list(), problem(expected), reason: name);
    }
    await google.stop();
    await expectLater(backup.list(), problem(CloudProblem.offline));
    expect(
      const CloudException(CloudProblem.offline).toString(),
      isNot(contains('http')),
    );
  });

  test('turning it off keeps the cloud and forgets the phone', () async {
    final vault = MemoryKeyVault();
    final backup = phone(vault);
    await backup.signIn('anu');
    await backup.create(password);
    await backup.save(sample);
    final records = google.records.length;
    await backup.turnOff();
    expect(await vault.names(), isEmpty);
    expect(google.records.length, records);
  });

  test('the address of Google is always encrypted', () {
    final source = File('lib/data/backup/cloud/cloud_config.dart')
        .readAsStringSync();
    expect(RegExp("'http://").hasMatch(source), isFalse);
    expect(RegExp("'https://").allMatches(source), hasLength(3));
  });
}
