import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

/// The SQLite library in this build cannot encrypt.
final class EncryptionMissingException implements Exception {
  const EncryptionMissingException();

  @override
  String toString() => 'EncryptionMissingException';
}

/// SQLite failed while the key was set, usually because of a damaged file.
final class DatabaseKeyException implements Exception {
  const DatabaseKeyException(this.code);

  final int code;

  @override
  String toString() => 'DatabaseKeyException($code)';
}

/// The phone could not write or open a file, mostly because it is full. The data
/// itself is fine.
final class PhoneRefusedException implements Exception {
  const PhoneRefusedException();

  @override
  String toString() => 'PhoneRefusedException';
}

const int databaseKeyLength = 32;

/// Opens [file] with [key] on a background isolate.
QueryExecutor openEncrypted(
  File file,
  Uint8List key, {
  required int schemaVersion,
}) {
  final hex = _hex(key);
  return NativeDatabase.createInBackground(
    file,
    setup: (db) {
      unlockDatabase(db, hex);
      _keepBeforeUpgrade(db, file, schemaVersion);
    },
  );
}

/// Where the previous version is kept while the new one proves itself.
File copyBeforeUpgrade(File file) => File('${file.path}.before');

/// An upgrade either happens completely or not at all. This copy is for the
/// case that it completes but was wrong. It is encrypted like the original.
void _keepBeforeUpgrade(sqlite.Database db, File file, int schemaVersion) {
  final version = db.userVersion;
  if (version == 0 || version >= schemaVersion) return;
  // Moves recent changes into the file itself, so that the copy is complete.
  db.select('PRAGMA wal_checkpoint(TRUNCATE)');
  final copy = copyBeforeUpgrade(file);
  // Half a copy must never look like a whole one.
  final unfinished = File('${copy.path}.tmp');
  try {
    file.copySync(unfinished.path);
    unfinished.renameSync(copy.path);
  } on FileSystemException {
    throw const PhoneRefusedException();
  }
}

/// Unlocks a raw connection. The order of these statements matters.
void unlockDatabase(sqlite.Database db, String keyHex) {
  // Plain SQLite ignores PRAGMA key without any error and would then store
  // everything unencrypted. Only the encrypted build answers this one.
  if (db.select('PRAGMA cipher').isEmpty) {
    throw const EncryptionMissingException();
  }
  // Named explicitly, so a changed library default cannot lock anyone out.
  db.execute("PRAGMA cipher = 'chacha20'");
  try {
    // A raw random key needs no slow key derivation at every start.
    db.execute('PRAGMA key = "raw:hex:$keyHex"');
  } on sqlite.SqliteException catch (e) {
    // The original error contains the statement, and so the key.
    throw DatabaseKeyException(e.extendedResultCode);
  }
  db
    // PRAGMA key succeeds even with a wrong key. Reading proves it.
    ..select('SELECT count(*) FROM sqlite_master')
    ..execute('PRAGMA foreign_keys = ON')
    ..execute('PRAGMA journal_mode = WAL')
    ..execute('PRAGMA temp_store = MEMORY');
}

String databaseKeyHex(Uint8List key) => _hex(key);

String _hex(Uint8List key) {
  if (key.length != databaseKeyLength) {
    throw ArgumentError('A database key must be $databaseKeyLength bytes');
  }
  return [for (final b in key) b.toRadixString(16).padLeft(2, '0')].join();
}
