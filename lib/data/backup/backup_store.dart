import 'dart:isolate';

import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import '../db/app_database.dart';
import '../stores/settings_store.dart';
import 'schemas.dart';
import 'sealed_box.dart';
import 'snapshot.dart';

/// Copies the whole database out, and back in.
class BackupStore {
  const BackupStore(this._db);

  /// Only make sense on the phone they were saved on.
  static const _leftOut = {
    'entryDraft',
    'askedDrafts',
    'typedBills',
    'setupDraft',
    'checkDeclined',
    'updateMemory',
    'homeAmounts',
    'homeUsual',
    'addWithoutPin',
    'homeTicks',
    'linkSharing',
    'live',
    'backupReminder',
  };

  /// Answers about using the internet, and about what the home screen shows and
  /// Event Counter sees. One given on this phone outlives a restore, so that an old Yes never takes the
  /// place of a later No.
  static const _staysHere = [
    'updates',
    'updateMemory',
    'homeAmounts',
    'homeUsual',
    'addWithoutPin',
    'linkSharing',
    'backupReminder',
  ];

  final AppDatabase _db;

  Future<Snapshot> read() => _db.transaction(() async {
    final tables = <String, List<Map<String, Object?>>>{};
    for (final table in _db.allTables) {
      final name = table.actualTableName;
      final rows = await _db.customSelect('SELECT * FROM "$name"').get();
      tables[name] = [
        for (final row in rows)
          if (name != 'settings' || !_leftOut.contains(row.data['key']))
            row.data,
      ];
    }
    return Snapshot(
      schema: _db.schemaVersion,
      createdAt: DateTime.now(),
      tables: tables,
    );
  });

  /// Replaces everything but [_staysHere] with [snapshot], or changes nothing at
  /// all.
  ///
  /// It is first rebuilt in memory, with every rule of the real database, so a
  /// damaged or made-up backup is refused before anything here is touched.
  ///
  /// [keep] gets what is here at the last moment, when nothing can be added any
  /// more that it would not know. Nothing is replaced when it fails.
  Future<void> replaceWith(
    Snapshot snapshot, {
    Future<void> Function(Snapshot before)? keep,
  }) async {
    final rebuilt = await _rebuild(snapshot);
    await _db.transaction(() async {
      if (keep != null) await keep(await read());
      // Rows that belong together can then go in in any order.
      await _db.customStatement('PRAGMA defer_foreign_keys = ON');
      // Without it, every deleted entry makes SQLite look through all others.
      await _db.customStatement(
        'CREATE INDEX temporary_refers_to ON entries (refers_to)',
      );
      final answers = await (_db.select(
        _db.settings,
      )..where((row) => row.key.isIn(_staysHere))).get();
      for (final table in _db.allTables) {
        await _db.customStatement('DELETE FROM "${table.actualTableName}"');
      }
      await _db.batch((batch) {
        for (final MapEntry(key: name, value: rows) in rebuilt.tables.entries) {
          for (final row in rows) {
            final columns = row.keys.toList();
            batch.customStatement(
              'INSERT INTO "$name" (${columns.map((c) => '"$c"').join(', ')}) '
              'VALUES (${List.filled(columns.length, '?').join(', ')})',
              [for (final column in columns) row[column]],
            );
          }
        }
      });
      for (final MapEntry(key: name, value: rows) in rebuilt.tables.entries) {
        final count = await _db
            .customSelect('SELECT count(*) AS n FROM "$name"')
            .getSingle();
        if (count.read<int>('n') != rows.length) {
          throw StateError('Not every row of $name was restored');
        }
      }
      // Only now, because the rows were just counted.
      for (final answer in answers) {
        await _db.into(_db.settings).insertOnConflictUpdate(answer);
      }
      await _expectConsistent(_db);
      await _db.customStatement('DROP INDEX temporary_refers_to');
    });
    _db.markTablesUpdated(_db.allTables);
  }

  /// Proves that a backup can be restored, without changing anything.
  Future<void> check(Snapshot snapshot) => _rebuild(snapshot);

  /// Not on the main isolate: years of entries would freeze the page.
  static Future<Snapshot> _rebuild(Snapshot snapshot) =>
      Isolate.run(() => _rebuildHere(snapshot));

  static Future<Snapshot> _rebuildHere(Snapshot snapshot) async {
    if (snapshot.schema > AppDatabase.currentVersion) {
      throw const NewerBackupException();
    }
    final statements = backupSchemas[snapshot.schema];
    if (statements == null) throw const NotABackupException();

    final copy = AppDatabase(
      NativeDatabase.memory(setup: (raw) => _fill(raw, statements, snapshot)),
    );
    try {
      // Opening it runs the same upgrades as on a phone.
      final upgraded = await BackupStore(copy).read();
      await _expectConsistent(copy);
      // Reads every value the way the app will, so that nothing in a backup can
      // stop the app from starting.
      for (final table in copy.allTables) {
        await copy.select(table).get();
      }
      final settings = SettingsStore(copy);
      await settings.calendar();
      await settings.currency();
      await settings.look();
      return upgraded;
    } on NotABackupException {
      rethrow;
    } on Object {
      throw const NotABackupException();
    } finally {
      await copy.close();
    }
  }

  static void _fill(
    sqlite.Database raw,
    List<String> statements,
    Snapshot snapshot,
  ) {
    raw.execute('PRAGMA foreign_keys = OFF');
    for (final statement in statements) {
      raw.execute(statement);
    }
    final ours = {
      for (final table in raw.select(
        "SELECT name FROM sqlite_master WHERE type = 'table'",
      ))
        table['name'] as String,
    };
    raw.execute('BEGIN');
    for (final MapEntry(key: name, value: rows) in snapshot.tables.entries) {
      // Names from the file are compared with the real ones before any use.
      if (!ours.contains(name)) throw const NotABackupException();
      final known = {
        for (final column in raw.select(
          'SELECT name FROM pragma_table_info(?)',
          [name],
        ))
          column['name'] as String,
      };
      sqlite.PreparedStatement? insert;
      var columns = const <String>[];
      for (final row in rows) {
        // Every row of a table normally has the same columns.
        if (insert == null || !_isSame(columns, row.keys)) {
          columns = row.keys.toList();
          if (!known.containsAll(columns)) throw const NotABackupException();
          insert?.close();
          insert = raw.prepare(
            'INSERT INTO "$name" (${columns.map((c) => '"$c"').join(', ')}) '
            'VALUES (${List.filled(columns.length, '?').join(', ')})',
          );
        }
        insert.execute(row.values.toList());
      }
      insert?.close();
    }
    raw
      ..execute('COMMIT')
      ..execute('PRAGMA user_version = ${snapshot.schema}')
      ..execute('PRAGMA foreign_keys = ON');
  }

  static bool _isSame(List<String> columns, Iterable<String> keys) {
    var i = 0;
    for (final key in keys) {
      if (i >= columns.length || columns[i++] != key) return false;
    }
    return i == columns.length;
  }

  static Future<void> _expectConsistent(AppDatabase db) async {
    final broken = await db.customSelect('PRAGMA foreign_key_check').get();
    if (broken.isNotEmpty) throw const NotABackupException();
  }
}
