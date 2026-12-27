import 'dart:typed_data';

import 'package:spendlight/data/security/key_vault.dart';

class MemoryKeyVault implements KeyVault {
  final Map<String, Uint8List> secrets = {};

  /// When set, reading fails the way a broken Keystore does.
  KeyVaultProblem? failure;

  /// When set, the phone cannot store anything new either.
  bool cannotStore = false;

  @override
  Future<Uint8List?> read(String name) async {
    if (!secrets.containsKey(name)) return null;
    if (failure case final problem?) throw KeyVaultException(problem);
    return secrets[name];
  }

  @override
  Future<void> create(String name, Uint8List value) async {
    if (cannotStore) {
      throw const KeyVaultException(KeyVaultProblem.unavailable);
    }
    if (secrets.containsKey(name)) {
      throw const KeyVaultException(KeyVaultProblem.exists);
    }
    secrets[name] = value;
  }

  @override
  Future<void> put(String name, Uint8List value) async => secrets[name] = value;

  @override
  Future<void> delete(String name) async => secrets.remove(name);

  @override
  Future<List<String>> names() async => secrets.keys.toList();

  @override
  Future<void> reset() async => secrets.clear();
}
