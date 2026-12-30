import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../../domain/lock_rules.dart';
import 'key_vault.dart';
import 'steady_clock.dart';

/// Turns a PIN into something that cannot be turned back.
typedef PinHasher = Future<List<int>> Function(String pin, List<int> salt);

/// Deliberately slow, so that a copied hash is expensive to guess from. Runs
/// on another isolate, so the screen keeps moving.
Future<List<int>> hashPin(String pin, List<int> salt) => Isolate.run(
  () async =>
      (await Argon2id(
            memory: 19 * 1024,
            iterations: 2,
            parallelism: 1,
            hashLength: 32,
          ).deriveKey(secretKey: SecretKey(utf8.encode(pin)), nonce: salt))
          .extractBytes(),
);

final class LockSettings {
  const LockSettings({
    required this.useBiometrics,
    required this.delay,
    this.digits = longPin,
  });

  final bool useBiometrics;

  /// How long the app can be away before it asks again.
  final Duration delay;

  /// How many the PIN has. Known by the PIN itself, so it is only read.
  final int digits;

  LockSettings withDigits(int digits) =>
      LockSettings(useBiometrics: useBiometrics, delay: delay, digits: digits);
}

sealed class PinResult {
  const PinResult();
}

final class PinRight extends PinResult {
  const PinRight();
}

final class PinWrong extends PinResult {
  const PinWrong({required this.triesLeft, required this.wait});

  final int triesLeft;
  final Duration wait;
}

/// Not checked at all, because of earlier wrong tries.
final class PinMustWait extends PinResult {
  const PinMustWait(this.wait);

  final Duration wait;
}

/// The PIN and lock preferences.
///
/// They are kept in the key vault rather than the database, because they are
/// needed before the database may be opened. The lock controls access. The
/// database is encrypted with its own random key whether or not a lock is set.
class AppLock {
  AppLock(this._vault, {PinHasher? hasher, SteadyClock? clock})
    : _hash = hasher ?? hashPin,
      _clock = clock ?? phoneClock;

  static const _lock = 'lock';
  static const _tries = 'lock_tries';

  final KeyVault _vault;
  final PinHasher _hash;
  final SteadyClock _clock;

  /// Null when no lock is set. Throws when one is set but cannot be read, which
  /// must never be taken for "no lock".
  Future<LockSettings?> settings() async {
    final stored = await _readJson(_lock);
    if (stored == null) return null;
    return LockSettings(
      useBiometrics: stored['biometrics'] == true,
      delay: Duration(seconds: stored['delay']! as int),
      digits: stored['digits'] as int? ?? longPin,
    );
  }

  Future<void> setPin(String pin, LockSettings settings) async {
    final random = Random.secure();
    final salt = List.generate(16, (_) => random.nextInt(256));
    final hash = await _hash(pin, salt);
    await _writeJson(_lock, {
      'version': 1,
      'salt': base64Encode(salt),
      'hash': base64Encode(hash),
      'digits': pin.length,
      'biometrics': settings.useBiometrics,
      'delay': settings.delay.inSeconds,
    });
    await _vault.delete(_tries);
  }

  Future<void> change(LockSettings settings) async {
    final stored = await _readJson(_lock);
    if (stored == null) return;
    await _writeJson(_lock, {
      ...stored,
      'biometrics': settings.useBiometrics,
      'delay': settings.delay.inSeconds,
    });
  }

  Future<void> remove() async {
    await _vault.delete(_lock);
    await _vault.delete(_tries);
  }

  /// The pause that is still running, or zero.
  Future<Duration> currentWait() async {
    final tries = await _readTries();
    final wait = waitAfter(tries.failures);
    if (wait == Duration.zero) return wait;
    final now = await _clock();
    if (now.boot != tries.boot || now.elapsed < tries.elapsed) {
      // The phone was restarted, so it is not known how long ago the last try
      // was. The pause starts again.
      await _writeTries(tries.failures, now);
      return wait;
    }
    final left = wait - Duration(milliseconds: now.elapsed - tries.elapsed);
    return left.isNegative ? Duration.zero : left;
  }

  Future<PinResult> check(String pin) async {
    final wait = await currentWait();
    if (wait > Duration.zero) return PinMustWait(wait);

    final stored = await _readJson(_lock);
    if (stored == null) throw StateError('No PIN is set');
    // Counted before checking, so closing the app during a check is not a way
    // to guess for free.
    final failures = (await _readTries()).failures + 1;
    await _writeTries(failures, await _clock());

    final hash = await _hash(pin, base64Decode(stored['salt']! as String));
    if (_isSame(hash, base64Decode(stored['hash']! as String))) {
      await _vault.delete(_tries);
      return const PinRight();
    }
    return PinWrong(triesLeft: triesLeft(failures), wait: waitAfter(failures));
  }

  /// Forgets wrong tries after the owner proved who they are another way.
  Future<void> clearTries() => _vault.delete(_tries);

  Future<({int failures, int elapsed, String boot})> _readTries() async {
    final stored = await _readJson(_tries);
    return (
      failures: stored?['failures'] as int? ?? 0,
      elapsed: stored?['elapsed'] as int? ?? 0,
      boot: stored?['boot'] as String? ?? '',
    );
  }

  Future<void> _writeTries(int failures, SteadyMoment last) => _writeJson(
    _tries,
    {'failures': failures, 'elapsed': last.elapsed, 'boot': last.boot},
  );

  Future<Map<String, Object?>?> _readJson(String name) async {
    final bytes = await _vault.read(name);
    return bytes == null
        ? null
        : jsonDecode(utf8.decode(bytes)) as Map<String, Object?>;
  }

  Future<void> _writeJson(String name, Map<String, Object?> value) =>
      _vault.put(name, Uint8List.fromList(utf8.encode(jsonEncode(value))));

  /// Takes the same time wherever the first difference is.
  static bool _isSame(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var difference = 0;
    for (var i = 0; i < a.length; i++) {
      difference |= a[i] ^ b[i];
    }
    return difference == 0;
  }
}
