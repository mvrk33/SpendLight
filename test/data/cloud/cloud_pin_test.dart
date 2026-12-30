import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/backup/backup_store.dart';
import 'package:spendlight/data/backup/cloud/cloud_api.dart';
import 'package:spendlight/data/backup/cloud/cloud_backup.dart';
import 'package:spendlight/data/backup/sealed_box.dart';
import 'package:spendlight/data/backup/snapshot.dart';
import 'package:spendlight/data/db/app_database.dart';

import '../memory_key_vault.dart';
import '../sample_data.dart';
import 'cloud_backup_test.dart' show password, problem;
import 'fake_google.dart';

const pin = '4071';
const otherPin = '830264';
const cost = PasswordCost(memoryKib: 64, passes: 1);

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

  CloudBackup phone([MemoryKeyVault? vault]) {
    final backup = CloudBackup(
      google.config,
      vault ?? MemoryKeyVault(),
      cost: cost,
    );
    addTearDown(backup.close);
    return backup;
  }

  /// With a PIN and one backup.
  Future<CloudBackup> ready([MemoryKeyVault? vault]) async {
    final backup = phone(vault);
    expect(await backup.signIn('anu'), isFalse);
    expect(await backup.offersPin(), isTrue);
    expect(await backup.createPin(pin), isTrue);
    await backup.save(sample);
    return backup;
  }

  Future<CloudBackup> another([MemoryKeyVault? vault]) async {
    final backup = phone(vault);
    expect(await backup.signIn('anu'), isTrue);
    return backup;
  }

  /// Everything can be read again on a phone that only has [secret].
  Future<void> opensWith(String secret) async {
    final backup = await another();
    if ((await backup.way()).opens == CloudOpens.pin) {
      expect(await backup.unlockWithPin(secret), isA<RightPin>());
    } else {
      await backup.unlock(secret);
    }
    final copies = await backup.list();
    expect(copies, isNotEmpty);
    expect(
      await (await backup.load(copies.first)).fingerprint(),
      await sample.fingerprint(),
    );
  }

  Map<String, Object?> fields(String path) =>
      google.records[google.name('users/anu$path')]!.fields;
  String lockNow() => (fields('')['lock']! as Map)['stringValue'] as String;
  int number(String name, [String? lock]) => int.parse(
    ((fields('/locks/${lock ?? lockNow()}/about/tries')[name]!
            as Map)['integerValue'])
        as String,
  );
  void change(String path, Map<String, Object?> more) {
    final name = google.name('users/anu$path');
    final old = google.records[name];
    google.records[name] = (
      fields: {...?old?.fields, ...more},
      version: 'x${google.records.length}${more.hashCode}',
    );
  }

  Map<String, Object?> bytes(List<int> value) => {
    'bytesValue': base64Encode(value),
  };

  /// What somebody can do who has only the Google account: a lock with the right
  /// name for the key, but another key.
  Future<PinLock> foreignLock({String secret = '9999'}) async {
    final name = (fields('')['key']! as Map)['stringValue'] as String;
    final key = Uint8List.fromList([
      for (var i = 0; i < 16; i += 2)
        int.parse(name.substring(i, i + 2), radix: 16),
      for (var i = 0; i < 32; i++) i,
    ]);
    final lock = await PinLock.make(secret, key, cost);
    google.records.removeWhere((name, _) => name.contains('/locks/'));
    final account = google.name('users/anu');
    google.records[account] = (
      fields: {
        for (final MapEntry(:key, :value) in lock.account.entries)
          key: switch (value) {
            final int number => {'integerValue': '$number'},
            final Uint8List data => bytes(data),
            final String text => {'stringValue': text},
            _ => {'timestampValue': google.now.toIso8601String()},
          },
      },
      version: 'foreign',
    );
    change('/locks/${lock.id}', {
      'check': bytes(lock.check),
      'proof': {'stringValue': await lock.proof},
    });
    change('/locks/${lock.id}/about/key', {'key': bytes(lock.key)});
    change('/locks/${lock.id}/about/tries', {
      'n': {'integerValue': '0'},
      'count': {'integerValue': '0'},
      'at': {'timestampValue': google.now.toIso8601String()},
    });
    return lock;
  }

  /// The key in the lock is damaged, so the right PIN opens nothing.
  void spoil() {
    final path = '/locks/${lockNow()}/about/key';
    change(path, {
      'key': bytes([
        ...base64Decode((fields(path)['key']! as Map)['bytesValue'] as String)
            .take(8),
        ...List.filled(32, 7),
      ]),
    });
  }

  group('a new phone', () {
    test('gets everything back with the PIN', () async {
      final vault = MemoryKeyVault();
      await ready(vault);
      // What the PIN can be worked out from is gone after the check.
      expect(await vault.names(), unorderedEquals(['cloud', 'cloud_key']));
      expect(google.sent.toString(), isNot(contains('"$pin"')));

      final other = await another();
      final way = await other.way();
      expect((way.opens, way.digits), (CloudOpens.pin, 4));
      final wrong = await other.unlockWithPin('1111');
      expect((wrong as WrongPin).left, 9);
      expect(await other.hasKey(), isFalse);
      expect(number('count'), 1);
      expect(await other.unlockWithPin(pin), isA<RightPin>());
      expect(number('count'), 0);
      expect(
        google.records.keys.where((name) => name.contains('/answers/')),
        isEmpty,
      );
      expect((await other.list()).single.entries, sample.entries);
      expect((await other.state())!.guard.lock, lockNow());
    });

    test(
      'is shut out after ten wrong ones, and after thirty for good',
      () async {
        final first = await ready();
        final other = await another();
        for (var day = 0; day < 3; day++) {
          for (var i = 9; i > 0; i--) {
            final answer = await other.unlockWithPin('1111');
            expect((answer as WrongPin).left, i);
          }
          final last = await other.unlockWithPin('1111');
          if (day == 2) {
            expect(last, isA<UsedUpPin>());
            break;
          }
          expect((last as ShutPin).wait, const Duration(days: 1));
          google.now = google.now.add(const Duration(hours: 5));
          final shut = await other.unlockWithPin(pin);
          expect((shut as ShutPin).wait, const Duration(hours: 19));
          expect(number('count'), (day + 1) * 10);
          google.now = google.now.add(const Duration(hours: 19));
        }
        google.now = google.now.add(const Duration(days: 30));
        expect(await other.unlockWithPin(pin), isA<UsedUpPin>());
        // The phone with the key hears of it, and a new PIN helps.
        await first.watch();
        expect((await first.state())!.guard.tries, 30);
        await first.setPin(otherPin);
        expect((await first.state())!.guard.tries, 0);
        await opensWith(otherPin);
      },
    );

    test('calls no PIN wrong when the reply got lost', () async {
      await ready();
      final other = await another();
      google.losesNextAnswer = true;
      expect(await other.unlockWithPin(pin), isA<RightPin>());

      final third = await another();
      google.losesNextAnswer = true;
      await expectLater(
        third.unlockWithPin('1111'),
        problem(CloudProblem.offline),
      );
      // The answer before is known to be there, and only counts once.
      expect(await third.unlockWithPin(pin), isA<RightPin>());
    });

    test(
      'goes on with the right answer when the connection comes back',
      () async {
        await ready();
        final other = await another();
        final before = number('n');
        google.afterCommit = () => google.losesReads = 3;
        await expectLater(
          other.unlockWithPin(pin),
          problem(CloudProblem.offline),
        );
        expect(number('n'), before + 1);
        expect(await other.unlockWithPin(pin), isA<RightPin>());
        // Read again and closed, without another answer.
        expect(number('n'), before + 2);
      },
    );

    test('waits two minutes after it was started again in between', () async {
      await ready();
      final vault = MemoryKeyVault();
      final other = await another(vault);
      google.afterCommit = () => google.losesReads = 3;
      await expectLater(
        other.unlockWithPin(pin),
        problem(CloudProblem.offline),
      );
      final later = phone(vault);
      google.now = google.now.add(const Duration(seconds: 30));
      final busy = await later.unlockWithPin(pin);
      expect((busy as BusyPin).wait, const Duration(seconds: 90));
      expect(number('count'), 1);
      google.now = google.now.add(const Duration(seconds: 90));
      expect(await later.unlockWithPin(pin), isA<RightPin>());
      expect(number('count'), 0);
    });

    test('is not told a wrong thing when another one is quicker', () async {
      await ready();
      final a = await another();
      google.beforeCommit = () {
        // As if somebody had answered since the number was read.
        final lock = '/locks/${lockNow()}';
        change('$lock/about/tries', {
          'n': {'integerValue': '${number('n') + 1}'},
          'count': {'integerValue': '1'},
        });
      };
      expect(await a.unlockWithPin(pin), isA<RightPin>());
    });
  });

  group('setting it', () {
    test('goes from a password to a PIN and back', () async {
      final first = phone();
      await first.signIn('anu');
      await first.create(password);
      await first.save(sample);
      expect((await first.state())!.guard.hasPin, isFalse);
      await first.setPin(pin);
      expect((await first.state())!.guard.hasPin, isTrue);
      await opensWith(pin);
      await first.setPin(otherPin);
      await opensWith(otherPin);
      await first.changePassword(password);
      expect((await first.state())!.guard.lock, isEmpty);
      await opensWith(password);
      expect(
        google.records.keys.where((name) => name.contains('/locks/')),
        isEmpty,
      );
      await first.save(sample);
      await first.changePassword('another long password');
      await opensWith('another long password');
    });

    test('is not offered with the old rules, which change nothing', () async {
      google.knowsPins = false;
      final first = phone();
      await first.signIn('anu');
      expect(await first.offersPin(), isFalse);
      await expectLater(first.createPin(pin), problem(CloudProblem.refused));
      expect(await first.hasKey(), isFalse);
      expect(google.records, isEmpty);
      await first.create(password);
      await first.save(sample);
      await expectLater(first.setPin(pin), problem(CloudProblem.refused));
      expect(await first.pinCheck(), PinCheck.good);
      await opensWith(password);
    });

    for (final asksRulesFirst in [false, true]) {
      test('leaves the choice to a quicker phone, $asksRulesFirst', () async {
        google.asksRulesFirst = asksRulesFirst;
        final a = phone();
        await a.signIn('anu');
        final b = phone();
        await b.signIn('anu');
        await a.createPin(pin);
        final taken = {...google.records};
        google.records.clear();
        google.beforeCommit = () => google.records.addAll(taken);
        expect(await b.createPin(otherPin), isFalse);
        expect(await b.hasKey(), isFalse);
        expect(await b.pinCheck(), PinCheck.good);
        await a.save(sample);
        await opensWith(pin);

        // And when the PIN is changed on both.
        expect(await b.unlockWithPin(pin), isA<RightPin>());
        google.beforeCommit = () =>
            change('', {'savedAt': fields('')['savedAt']});
        await expectLater(
          a.setPin(otherPin),
          problem(CloudProblem.changedElsewhere),
        );
        await opensWith(pin);
      });
    }

    test('is certain also when a reply gets lost', () async {
      final vault = MemoryKeyVault();
      final first = await ready(vault);
      google.losesNextAnswer = true;
      await first.setPin(otherPin);
      await opensWith(otherPin);
      google.losesCommits = 1;
      await first.setPin(pin);
      await opensWith(pin);

      google.losesCommits = 2;
      await expectLater(
        first.setPin(otherPin),
        problem(CloudProblem.unsurePin),
      );
      expect(await first.pinCheck(), PinCheck.waiting);
      await opensWith(pin);
      // The app is closed and opened again.
      final later = phone(vault);
      await later.settle();
      expect(await later.pinCheck(), PinCheck.good);
      await opensWith(otherPin);
    });

    test('a first PIN whose reply got lost is not forgotten', () async {
      final vault = MemoryKeyVault();
      final first = phone(vault);
      await first.signIn('anu');
      google
        ..losesNextAnswer = true
        ..afterCommit = () => google.losesReads = 9;
      await expectLater(first.createPin(pin), problem(CloudProblem.unsurePin));
      google.losesReads = 0;
      expect(await first.hasKey(), isFalse);
      final later = phone(vault);
      await later.settle();
      expect(await later.hasKey(), isTrue);
      await later.save(sample);
      await opensWith(pin);
    });

    test('gives way when another phone has decided meanwhile', () async {
      final vault = MemoryKeyVault();
      final first = await ready(vault);
      google.losesCommits = 2;
      await expectLater(
        first.setPin(otherPin),
        problem(CloudProblem.unsurePin),
      );
      final other = await another();
      await other.unlockWithPin(pin);
      await other.changePassword(password);
      await first.settle();
      expect(await first.pinCheck(), PinCheck.good);
      await opensWith(password);
      await first.watch();
      expect((await first.state())!.guard.other, isEmpty);
      await first.acceptOther();
      expect((await first.state())!.guard.lock, isEmpty);
      expect((await first.state())!.guard.other, isNull);
    });

    test('says that it is not sure until the PIN was tried', () async {
      final vault = MemoryKeyVault();
      final first = await ready(vault);
      google.afterCommit = () => google.losesReads = 9;
      await first.setPin(otherPin);
      google.losesReads = 0;
      expect(await first.pinCheck(), PinCheck.waiting);
      await first.save(sample);
      await phone(vault).settle();
      expect(await first.pinCheck(), PinCheck.good);
      await opensWith(otherPin);
    });

    test('puts the password back when the PIN does not open it', () async {
      final first = phone();
      await first.signIn('anu');
      await first.create(password);
      await first.save(sample);
      google.afterCommit = spoil;
      await expectLater(first.setPin(pin), problem(CloudProblem.pinUndone));
      expect(await first.pinCheck(), PinCheck.undone);
      await first.forgetCheck();
      expect(await first.pinCheck(), PinCheck.good);
      await opensWith(password);
    });

    test('sets the same PIN once more, and then stops', () async {
      final first = await ready();
      google.afterCommit = spoil;
      await first.setPin(otherPin);
      expect(await first.pinCheck(), PinCheck.good);
      await opensWith(otherPin);

      // What is made after the first check is spoilt as well.
      void again() {
        if (google.records.containsKey(
          google.name('users/anu/locks/${lockNow()}/about/key'),
        )) {
          spoil();
        }
        google.afterCommit = again;
      }

      google.afterCommit = again;
      await expectLater(first.setPin(pin), problem(CloudProblem.pinFailed));
      google.afterCommit = null;
      expect(await first.pinCheck(), PinCheck.failed);
      await first.settle();
      expect(await first.pinCheck(), PinCheck.failed);
      await first.save(sample);
      await first.setPin(pin);
      expect(await first.pinCheck(), PinCheck.good);
      await opensWith(pin);
    });

    test('asks for another PIN when somebody else tried this one', () async {
      final first = await ready();
      google.afterCommit = () {
        spoil();
        change('/locks/${lockNow()}/about/tries', {
          'n': {'integerValue': '3'},
          'count': {'integerValue': '3'},
        });
      };
      await expectLater(first.setPin(otherPin), problem(CloudProblem.pinTaken));
    });
  });

  group('a forgotten PIN', () {
    test('is replaced after three days', () async {
      final first = await ready();
      final vault = MemoryKeyVault();
      final other = await another(vault);
      final asked = await other.askForReset();
      expect(asked.state, PinResetState.waiting);
      expect(asked.isDue, isFalse);
      await expectLater(
        other.openReset(),
        problem(CloudProblem.changedElsewhere),
      );

      google.now = google.now.add(const Duration(days: 2, hours: 23));
      await first.watch();
      expect((await first.state())!.guard.wishAt, asked.askedAt);
      // Asking twice does not start the three days again.
      expect((await other.askForReset()).askedAt, asked.askedAt);
      google.now = google.now.add(const Duration(hours: 1));
      final later = phone(vault);
      expect((await later.way()).reset.isDue, isTrue);
      final copies = await later.openReset();
      expect(copies.single.entries, sample.entries);
      // Not before the user has said that this is theirs.
      expect(await later.hasKey(), isFalse);
      await later.setPin(otherPin);
      expect(await later.hasKey(), isTrue);
      expect(await later.hasAsked(), isFalse);
      await opensWith(otherPin);

      await first.watch();
      final guard = (await first.state())!.guard;
      expect(guard.wishAt, isNull);
      expect(guard.other, lockNow());
    });

    test('is stopped by a phone with the backup', () async {
      final first = await ready();
      final other = await another();
      final asked = await other.askForReset();
      await first.watch();
      google.losesNextAnswer = true;
      await first.stopWish();
      expect((await first.state())!.guard.wishAt, isNull);
      google.now = google.now.add(const Duration(days: 4));
      final way = await other.way();
      expect(way.reset.state, PinResetState.stopped);
      expect(way.reset.isDue, isFalse);
      await expectLater(
        other.openReset(),
        problem(CloudProblem.changedElsewhere),
      );
      final again = await other.askForReset();
      expect(again.state, PinResetState.waiting);
      expect(again.askedAt, isNot(asked.askedAt));
    });

    test('two phones do not take the wait from each other unasked', () async {
      await ready();
      final a = await another();
      final b = await another();
      await a.askForReset();
      google.now = google.now.add(const Duration(days: 1));
      expect((await b.askForReset()).state, PinResetState.other);
      expect((await a.way()).reset.state, PinResetState.waiting);
      expect(
        (await b.askForReset(replaces: true)).state,
        PinResetState.waiting,
      );
      expect((await a.way()).reset.state, PinResetState.replaced);
    });

    test('ends when the PIN is remembered or changed', () async {
      final first = await ready();
      final a = await another();
      await a.askForReset();
      final b = await another();
      expect(await a.unlockWithPin(pin), isA<RightPin>());
      await first.watch();
      expect((await first.state())!.guard.wishAt, isNull);

      await b.askForReset(replaces: true);
      await first.setPin(otherPin);
      expect((await b.way()).reset.state, PinResetState.over);
      expect(await b.unlockWithPin(otherPin), isA<RightPin>());
      expect(await b.hasAsked(), isFalse);
    });

    test('gives no key that opens no backup', () async {
      await ready();
      final slots = {
        for (final MapEntry(:key, :value) in google.records.entries)
          if (key.contains('/slots/')) key: value,
      };
      await foreignLock();
      expect(google.records, containsPair(slots.keys.first, isNotNull));
      final other = await another();
      await other.askForReset();
      google.now = google.now.add(const Duration(days: 3));
      expect(await other.openReset(), isEmpty);
      await expectLater(
        other.setPin(otherPin),
        throwsA(isA<CannotOpenException>()),
      );
      expect(await other.hasKey(), isFalse);
    });
  });

  group('a lock of somebody else', () {
    test('is noticed, and taken away with a new PIN', () async {
      final first = phone();
      await first.signIn('anu');
      await first.create(password);
      await first.save(sample);
      final foreign = await foreignLock();
      google.now = google.now.add(const Duration(days: 1));
      await first.save(sample);
      expect((await first.state())!.guard.other, foreign.id);
      await expectLater(first.setPin(pin), problem(CloudProblem.foreignLock));
      await expectLater(
        first.changePassword(password),
        problem(CloudProblem.foreignLock),
      );
      expect(lockNow(), foreign.id);
      await first.repair(pin: pin);
      expect((await first.state())!.guard.other, isNull);
      expect(
        google.records.keys.where((name) => name.contains(foreign.id)),
        isEmpty,
      );
      await opensWith(pin);
    });

    test('and with a password. Its wish cannot be stopped', () async {
      final first = await ready();
      await foreignLock();
      final thief = await another();
      await thief.askForReset();
      await first.watch();
      expect((await first.state())!.guard.wishAt, isNotNull);
      await expectLater(first.stopWish(), problem(CloudProblem.foreignLock));
      await first.repair(password: password);
      await opensWith(password);
      expect((await first.state())!.guard.lock, isEmpty);
    });

    test('a repair that broke off is finished, and the key stays', () async {
      final vault = MemoryKeyVault();
      final first = await ready(vault);
      await foreignLock();
      google.afterCommit = () {
        google
          ..losesReads = 9
          ..losesCommits = 9;
      };
      await expectLater(
        first.repair(pin: otherPin),
        throwsA(isA<CloudException>()),
      );
      google
        ..losesReads = 0
        ..losesCommits = 0;
      expect(google.records, isNot(contains(google.name('users/anu'))));
      final later = phone(vault);
      expect(await later.isRepairing(), isTrue);
      expect(await later.signIn('anu'), isFalse);
      expect(await later.hasKey(), isTrue);
      await later.save(sample);
      expect(await later.pinCheck(), PinCheck.good);
      await opensWith(otherPin);
    });
  });

  test('everything is deleted, also when somebody answers just then', () async {
    final first = await ready();
    final other = await another();
    await other.unlockWithPin('1111');
    google.beforeCommit = () {
      final lock = '/locks/${lockNow()}';
      final n = number('n');
      google.records.remove(google.name('users/anu$lock/answers/$n'));
      change('$lock/about/tries', {
        'n': {'integerValue': '${n + 1}'},
      });
      change('$lock/answers/${n + 1}', {
        'kind': {'stringValue': 'pin'},
      });
    };
    await first.deleteEverything();
    expect(google.records, isEmpty);
    expect(google.people, isEmpty);
  });

  test('version 1.7.0 left nothing that is misread', () {
    final state = CloudState.fromStored({
      'uid': 'anu',
      'email': 'a@b.c',
      'refresh': 'r',
    });
    expect(state.guard.lock, isNull);
    expect(state.guard.hasPin, isFalse);
    expect(CloudState.fromStored(state.toStored()).guard.lock, isNull);
  });
}
