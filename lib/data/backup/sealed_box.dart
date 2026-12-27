import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// The password is wrong or the data was changed. The two cannot be told apart.
final class CannotOpenException implements Exception {
  const CannotOpenException();
}

/// Not something this app made.
final class NotABackupException implements Exception {
  const NotABackupException();
}

/// Made by a newer version of the app.
final class NewerBackupException implements Exception {
  const NewerBackupException();
}

/// How much work turning a password into a key takes.
final class PasswordCost {
  const PasswordCost({required this.memoryKib, required this.passes});

  /// About half a second on a fast computer, and a few seconds on a phone.
  static const standard = PasswordCost(memoryKib: 64 * 1024, passes: 3);

  final int memoryKib;
  final int passes;
}

/// An encrypted file, readable only with its password or key.
///
/// Layout: `SPNDLGHT`, a version byte, the header length as four bytes, the
/// header as JSON, then the encrypted data. Everything before the data is
/// authenticated with it, so no part can be changed unnoticed.
abstract final class SealedBox {
  static const _magic = 'SPNDLGHT';
  static const _version = 1;
  static const _start = 13;

  static Future<Uint8List> sealWithPassword(
    Uint8List data,
    String password, {
    PasswordCost cost = PasswordCost.standard,
  }) => Isolate.run(() async {
    final salt = _random(16);
    final key = await _keyFrom(password, salt, cost);
    return _seal(data, key, {
      'kdf': 'argon2id',
      'memory': cost.memoryKib,
      'passes': cost.passes,
      'salt': base64Encode(salt),
    });
  });

  static Future<Uint8List> openWithPassword(
    Uint8List file,
    String password,
  ) async {
    final header = _headerOf(file);
    if (header case {
      'kdf': 'argon2id',
      'memory': final int memory,
      'passes': final int passes,
      'salt': final String salt,
    }) {
      // A made-up file must not be able to use up the phone's memory.
      if (memory < 8 || memory > 256 * 1024 || passes < 1 || passes > 10) {
        throw const NotABackupException();
      }
      return Isolate.run(() async {
        final key = await _keyFrom(
          password,
          base64Decode(salt),
          PasswordCost(memoryKib: memory, passes: passes),
        );
        return _open(file, key);
      });
    }
    throw const NotABackupException();
  }

  /// [about] is bound to the data without being secret. Opening needs the same.
  static Future<Uint8List> sealWithKey(
    Uint8List data,
    List<int> key, {
    Map<String, Object?> about = const {},
  }) => Isolate.run(() => _seal(data, SecretKey(key), about));

  /// Refuses a box that was made for something else than [about], such as one
  /// that was put in the place of another.
  static Future<Uint8List> openWithKey(
    Uint8List file,
    List<int> key, {
    Map<String, Object?> about = const {},
  }) {
    final header = _headerOf(file);
    for (final MapEntry(key: name, :value) in about.entries) {
      if (header[name] != value) throw const CannotOpenException();
    }
    return Isolate.run(() => _open(file, SecretKey(key)));
  }

  /// Whether [file] looks like one of these at all.
  static bool isOne(Uint8List file) =>
      file.length > _start &&
      latin1.decode(Uint8List.sublistView(file, 0, 8)) == _magic;

  static Future<SecretKey> _keyFrom(
    String password,
    List<int> salt,
    PasswordCost cost,
  ) => Argon2id(
    memory: cost.memoryKib,
    iterations: cost.passes,
    parallelism: 1,
    hashLength: 32,
  ).deriveKey(secretKey: SecretKey(utf8.encode(password)), nonce: salt);

  static Future<Uint8List> _seal(
    Uint8List data,
    SecretKey key,
    Map<String, Object?> about,
  ) async {
    final nonce = _random(24);
    final header = utf8.encode(
      jsonEncode({...about, 'nonce': base64Encode(nonce)}),
    );
    final start = BytesBuilder()
      ..add(latin1.encode(_magic))
      ..addByte(_version)
      ..add((ByteData(4)..setUint32(0, header.length)).buffer.asUint8List())
      ..add(header);
    final front = start.toBytes();
    final box = await Xchacha20.poly1305Aead().encrypt(
      data,
      secretKey: key,
      nonce: nonce,
      aad: front,
    );
    return (BytesBuilder(copy: false)
          ..add(front)
          ..add(box.cipherText)
          ..add(box.mac.bytes))
        .takeBytes();
  }

  static Future<Uint8List> _open(Uint8List file, SecretKey key) async {
    final header = _headerOf(file);
    final front = _start + _headerLength(file);
    const macLength = 16;
    if (file.length < front + macLength) throw const NotABackupException();
    final List<int> nonce;
    try {
      nonce = base64Decode(header['nonce']! as String);
    } on Object {
      throw const NotABackupException();
    }
    try {
      final data = await Xchacha20.poly1305Aead().decrypt(
        SecretBox(
          Uint8List.sublistView(file, front, file.length - macLength),
          nonce: nonce,
          mac: Mac(Uint8List.sublistView(file, file.length - macLength)),
        ),
        secretKey: key,
        aad: Uint8List.sublistView(file, 0, front),
      );
      return Uint8List.fromList(data);
    } on SecretBoxAuthenticationError {
      throw const CannotOpenException();
    } on ArgumentError {
      throw const NotABackupException();
    }
  }

  static int _headerLength(Uint8List file) =>
      ByteData.sublistView(file, 9, 13).getUint32(0);

  static Map<String, Object?> _headerOf(Uint8List file) {
    if (!isOne(file)) throw const NotABackupException();
    if (file[8] > _version) throw const NewerBackupException();
    final length = _headerLength(file);
    if (length > 4096 || file.length < _start + length) {
      throw const NotABackupException();
    }
    try {
      return jsonDecode(
        utf8.decode(Uint8List.sublistView(file, _start, _start + length)),
      ) as Map<String, Object?>;
    } on Object {
      throw const NotABackupException();
    }
  }

  static Uint8List _random(int length) {
    final random = Random.secure();
    return Uint8List.fromList([
      for (var i = 0; i < length; i++) random.nextInt(256),
    ]);
  }
}
