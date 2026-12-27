import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../security/key_vault.dart';
import 'app_database.dart';
import 'encrypted_database.dart';

sealed class OpenResult {
  const OpenResult();
}

final class DatabaseOpened extends OpenResult {
  const DatabaseOpened(this.database, {required this.isNew});

  final AppDatabase database;
  final bool isNew;
}

/// The app is locked, so nothing was opened.
final class DatabaseLocked extends OpenResult {
  const DatabaseLocked();
}

enum UnreadableReason {
  keyMissing,
  keyUnavailable,
  damaged,
  newerVersion,

  /// The phone is full, or did not let the app write. Making room helps.
  noRoom,
}

/// The data is still on the phone, untouched, but could not be opened.
final class DatabaseUnreadable extends OpenResult {
  const DatabaseUnreadable(this.reason, this.error);

  final UnreadableReason reason;
  final Object? error;
}

/// Finds, creates and sets aside the database file.
///
/// Rules that protect the user's data:
/// * A database that cannot be opened is never deleted or replaced here.
/// * Every database has its own key, named after the database. A key is never
///   reused or overwritten.
/// * Keys are cleared only when there is no database file of any kind.
class DatabaseHome {
  DatabaseHome(this.directory, this.vault, {this.keepOffBackups});

  static const _active = 'finance_';
  static const _setAside = 'unreadable_';

  /// What is of no use without a database: its key, those of copies beside it,
  /// and the sign-in for a cloud backup, which must not greet a new install.
  static const _worthless = [_keyPrefix, 'safety_', 'cloud'];

  final Directory directory;

  /// Leaves the folder out of the phone's own backups.
  final Future<void> Function(Directory directory)? keepOffBackups;

  final KeyVault vault;

  /// Whether any data is on this phone, readable or not.
  Future<bool> hasDatabase() async =>
      await directory.exists() &&
      ((await _files(_active)).isNotEmpty ||
          (await _files(_setAside)).isNotEmpty);

  /// Erases all data and every secret. The database must be closed. Files go
  /// first: if this stops halfway, what is left is unreadable, not exposed.
  Future<void> eraseEverything() async {
    if (await directory.exists()) await directory.delete(recursive: true);
    await vault.reset();
  }

  Future<OpenResult> open() async {
    await directory.create(recursive: true);
    try {
      await keepOffBackups?.call(directory);
    } on Object catch (_) {
      // What is in it is encrypted, with a key that stays on this phone.
    }
    await _finishSettingAside();
    final active = await _files(_active);

    if (active.isEmpty) {
      if ((await _files(_setAside)).isEmpty) {
        // iOS keeps secrets after the app is removed. With no database left,
        // they open nothing.
        for (final name in await vault.names()) {
          if (_worthless.any(name.startsWith)) await vault.delete(name);
        }
      }
      return _createNew();
    }

    final file = active.first;
    final Uint8List? key;
    try {
      key = await vault.read(_keyName(_idOf(file)));
    } on KeyVaultException catch (e) {
      return DatabaseUnreadable(switch (e.problem) {
        KeyVaultProblem.keyLost => UnreadableReason.keyMissing,
        KeyVaultProblem.unreadable => UnreadableReason.damaged,
        _ => UnreadableReason.keyUnavailable,
      }, e);
    }
    if (key == null) {
      return const DatabaseUnreadable(UnreadableReason.keyMissing, null);
    }
    return _open(file, key, isNew: false);
  }

  /// Keeps the unreadable database under another name and starts an empty one.
  /// Only after the user has chosen to start fresh.
  Future<OpenResult> startFresh() async {
    // The new key comes first. If the phone cannot store one, nothing has moved
    // and the old database is still there to try again.
    final (id, key) = await _createKey();
    for (final file in await _files(_active)) {
      await file.rename(_setAsidePath(_idOf(file)));
    }
    await _finishSettingAside();
    return _openNew(id, key);
  }

  String _setAsidePath(String id) => p.join(directory.path, '$_setAside$id.db');

  /// Recent changes can still be in a file beside the database, and one is
  /// useless without the other. The database is always moved first, so its name
  /// decides where the rest belongs, even after a crash halfway.
  Future<void> _finishSettingAside() async {
    for (final file in await _files(_setAside)) {
      final id = _idOf(file);
      for (final suffix in ['-wal', '-shm']) {
        final left = File(p.join(directory.path, '$_active$id.db$suffix'));
        if (await left.exists()) await left.rename('${file.path}$suffix');
      }
    }
  }

  Future<OpenResult> _createNew() async {
    final (id, key) = await _createKey();
    return _openNew(id, key);
  }

  /// The key is safely stored before the database exists. A crash in between
  /// leaves an unused key, never a database without one.
  Future<(String, Uint8List)> _createKey() async {
    final random = Random.secure();
    Uint8List bytes(int length) => Uint8List.fromList([
      for (var i = 0; i < length; i++) random.nextInt(256),
    ]);

    final id = [for (final b in bytes(8)) b.toRadixString(16).padLeft(2, '0')]
        .join();
    final key = bytes(databaseKeyLength);
    await vault.create(_keyName(id), key);
    return (id, key);
  }

  Future<OpenResult> _openNew(String id, Uint8List key) =>
      _open(File(p.join(directory.path, '$_active$id.db')), key, isNew: true);

  Future<OpenResult> _open(
    File file,
    Uint8List key, {
    required bool isNew,
  }) async {
    final copy = copyBeforeUpgrade(file);

    final database = AppDatabase(
      openEncrypted(file, key, schemaVersion: AppDatabase.currentVersion),
    );
    try {
      await database.customSelect('SELECT 1').get();
      // By then a wrong upgrade would have been noticed.
      if (await copy.exists() &&
          DateTime.now().difference(await copy.lastModified()) >
              const Duration(days: 7)) {
        await copy.delete();
      }
      return DatabaseOpened(database, isNew: isNew);
    } catch (e) {
      try {
        await database.close();
      } catch (_) {
        // It never opened, so there is nothing left to close.
      }
      // Drift wraps errors from its background isolate, so only the text is
      // reliable here.
      final text = e.toString();
      if (text.contains('EncryptionMissingException')) {
        throw const EncryptionMissingException();
      }
      return DatabaseUnreadable(
        text.contains('NewerDatabaseException')
            ? UnreadableReason.newerVersion
            : isPhoneAtFault(text)
            ? UnreadableReason.noRoom
            : UnreadableReason.damaged,
        e,
      );
    }
  }

  /// Whether an error means that the phone could not write, and not that the
  /// data is damaged.
  @visibleForTesting
  static bool isPhoneAtFault(String text) {
    if (text.contains('PhoneRefusedException')) return true;
    final found = RegExp(r'SqliteException\((\d+)\)').firstMatch(text)?[1];
    if (found == null) return false;
    final code = int.parse(found);
    // Busy, full, and unable to open a file, whatever the finer number says.
    if (const {5, 13, 14}.contains(code & 0xFF)) return true;
    // Writing, syncing or making a file longer. The last three are the file
    // beside the database that is made each time it is opened.
    return const {778, 1034, 1546, 4618, 4874, 5386}.contains(code);
  }

  static const _keyPrefix = 'dbkey_';

  String _keyName(String id) => '$_keyPrefix$id';

  String _idOf(File file) =>
      p.basenameWithoutExtension(file.path).split('_').last;

  Future<List<File>> _files(String prefix) async => [
    await for (final entity in directory.list())
      if (entity is File &&
          p.basename(entity.path).startsWith(prefix) &&
          entity.path.endsWith('.db'))
        entity,
  ]..sort((a, b) => a.path.compareTo(b.path));
}
