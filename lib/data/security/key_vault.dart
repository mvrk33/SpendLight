import 'package:flutter/services.dart';

enum KeyVaultProblem {
  /// The system key that protects the secrets is gone.
  keyLost,

  /// A stored secret cannot be decrypted.
  unreadable,

  /// Something is already stored under that name.
  exists,

  /// The system refused or failed. It may work later.
  unavailable,
}

final class KeyVaultException implements Exception {
  const KeyVaultException(this.problem, [this.detail]);

  final KeyVaultProblem problem;
  final String? detail;

  @override
  String toString() => 'KeyVaultException(${problem.name}, $detail)';
}

/// Small secrets protected by Android Keystore or the iOS Keychain.
///
/// Implementations must never replace the protecting key of a stored secret to
/// repair it, because that would destroy the only way into the user's data. A
/// lost key must also never stop another secret from being stored.
abstract interface class KeyVault {
  /// Null when nothing was ever stored under [name]. A secret that exists but
  /// cannot be read throws instead, so the two can never be confused.
  Future<Uint8List?> read(String name);

  /// Stores a new secret and refuses to replace one. The secret is safely on
  /// disk when the future completes.
  Future<void> create(String name, Uint8List value);

  /// Stores a secret, replacing any earlier one.
  Future<void> put(String name, Uint8List value);

  Future<void> delete(String name);

  Future<List<String>> names();

  /// Erases every secret. Only after the user has chosen to erase their data.
  Future<void> reset();
}

final class PlatformKeyVault implements KeyVault {
  const PlatformKeyVault();

  static const _channel = MethodChannel('spendlight/key_vault');

  Future<T?> _call<T>(String method, [Map<String, Object?>? arguments]) async {
    try {
      return await _channel.invokeMethod<T>(method, arguments);
    } on PlatformException catch (e) {
      throw KeyVaultException(switch (e.code) {
        'key_lost' => KeyVaultProblem.keyLost,
        'unreadable' => KeyVaultProblem.unreadable,
        'exists' => KeyVaultProblem.exists,
        _ => KeyVaultProblem.unavailable,
      }, e.message);
    }
  }

  @override
  Future<Uint8List?> read(String name) => _call('read', {'name': name});

  @override
  Future<void> create(String name, Uint8List value) =>
      _call<void>('create', {'name': name, 'value': value});

  @override
  Future<void> put(String name, Uint8List value) =>
      _call<void>('put', {'name': name, 'value': value});

  @override
  Future<void> delete(String name) => _call<void>('delete', {'name': name});

  @override
  Future<List<String>> names() async =>
      (await _call<List<Object?>>('names') ?? const []).cast<String>();

  @override
  Future<void> reset() => _call<void>('reset');
}
