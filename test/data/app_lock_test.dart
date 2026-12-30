import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/security/app_lock.dart';
import 'package:spendlight/data/security/key_vault.dart';
import 'package:spendlight/domain/lock_rules.dart';

import 'memory_key_vault.dart';

const settings = LockSettings(useBiometrics: true, delay: Duration(minutes: 5));

void main() {
  late MemoryKeyVault vault;
  late Duration now;
  late String boot;
  late AppLock lock;
  late int hashes;

  AppLock create() => AppLock(
    vault,
    clock: () async => (elapsed: now.inMilliseconds, boot: boot),
    hasher: (pin, salt) async {
      hashes++;
      return utf8.encode('$pin/$salt');
    },
  );

  setUp(() {
    vault = MemoryKeyVault();
    now = const Duration(hours: 5);
    boot = 'first';
    hashes = 0;
    lock = create();
  });

  Future<void> fail(int times) async {
    for (var i = 0; i < times; i++) {
      now += const Duration(hours: 1);
      expect(await lock.check('000000'), isA<PinWrong>());
    }
  }

  test(
    'there is no lock until one is set, and none after removing it',
    () async {
      expect(await lock.settings(), isNull);
      await lock.setPin('135790', settings);
      final stored = await create().settings();
      expect(stored!.useBiometrics, isTrue);
      expect(stored.delay, const Duration(minutes: 5));
      await lock.remove();
      expect(await lock.settings(), isNull);
      expect(vault.secrets, isEmpty);
    },
  );

  test(
    'it knows how many digits the PIN has, and older ones have six',
    () async {
      await lock.setPin('4826', settings);
      expect((await create().settings())!.digits, 4);
      expect(await lock.check('4826'), isA<PinRight>());
      await lock.change(settings);
      expect((await create().settings())!.digits, 4);
      final stored = jsonDecode(
        utf8.decode(vault.secrets['lock']!),
      ) as Map<String, Object?>..remove('digits');
      vault.secrets['lock'] = utf8.encode(jsonEncode(stored));
      expect((await create().settings())!.digits, 6);
    },
  );

  test('only the right PIN opens it', () async {
    await lock.setPin('135790', settings);
    expect(await lock.check('135791'), isA<PinWrong>());
    expect(await lock.check('135790'), isA<PinRight>());
  });

  test('the same PIN is stored differently every time', () async {
    await lock.setPin('135790', settings);
    final first = vault.secrets['lock']!;
    await lock.setPin('135790', settings);
    expect(vault.secrets['lock'], isNot(first));
    expect(utf8.decode(first).contains('135790'), isFalse);
  });

  test('pauses grow and stop at 15 minutes, and nothing is erased', () async {
    await lock.setPin('135790', settings);
    final waits = <Duration>[];
    for (var i = 0; i < 12; i++) {
      now += const Duration(hours: 1);
      waits.add((await lock.check('000000') as PinWrong).wait);
    }
    expect(waits.take(4).toSet(), {Duration.zero});
    expect(waits.skip(4).take(4), const [
      Duration(seconds: 30),
      Duration(minutes: 1),
      Duration(minutes: 5),
      Duration(minutes: 15),
    ]);
    expect(waits.last, const Duration(minutes: 15));
    now += const Duration(minutes: 15);
    expect(await lock.check('135790'), isA<PinRight>());
    expect(await lock.currentWait(), Duration.zero);
  });

  test('no PIN is checked during a pause, also after a restart', () async {
    await lock.setPin('135790', settings);
    await fail(5);
    final before = hashes;
    now += const Duration(seconds: 10);
    final result = await create().check('135790');
    expect((result as PinMustWait).wait, const Duration(seconds: 20));
    expect(hashes, before);
  });

  test('a try counts even when the app is closed during the check', () async {
    await lock.setPin('135790', settings);
    final interrupted = AppLock(
      vault,
      clock: () async => (elapsed: now.inMilliseconds, boot: boot),
      hasher: (_, _) => throw StateError('closed'),
    );
    for (var i = 0; i < 5; i++) {
      await expectLater(interrupted.check('1'), throwsStateError);
    }
    expect(await lock.check('135790'), isA<PinMustWait>());
  });

  test('restarting the phone does not end a pause', () async {
    await lock.setPin('135790', settings);
    await fail(5);
    now = const Duration(minutes: 2);
    boot = 'second';
    expect(await lock.currentWait(), const Duration(seconds: 30));
    now += const Duration(seconds: 31);
    expect(await lock.check('135790'), isA<PinRight>());
  });

  test('a lock that cannot be read is never taken for no lock', () async {
    await lock.setPin('135790', settings);
    vault.failure = KeyVaultProblem.keyLost;
    await expectLater(lock.settings(), throwsA(isA<KeyVaultException>()));
  });

  test('the real hash is stable and depends on the salt', () async {
    final salt = List.filled(16, 7);
    final one = await hashPin('135790', salt);
    expect(one, hasLength(32));
    expect(await hashPin('135790', salt), one);
    expect(await hashPin('135790', List.filled(16, 8)), isNot(one));
  });

  test('time away decides whether to lock', () {
    final left = DateTime(2027, 4, 12, 9);
    bool locks(Duration away, Duration delay) =>
        shouldLock(leftAt: left, now: left.add(away), delay: delay);
    const minute = Duration(minutes: 1);
    expect(locks(const Duration(seconds: 59), minute), isFalse);
    expect(locks(minute, minute), isTrue);
    expect(locks(Duration.zero, Duration.zero), isTrue);
    expect(locks(const Duration(hours: -1), minute), isTrue);
  });

  test('obvious PINs are recognised', () {
    for (final pin in ['000000', '123456', '987654']) {
      expect(isEasyPin(pin), isTrue, reason: pin);
    }
    expect(isEasyPin('135790'), isFalse);
    expect(isEasyPin('112233'), isFalse);
  });
}
