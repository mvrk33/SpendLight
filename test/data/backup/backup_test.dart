import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/backup/backup_store.dart';
import 'package:spendlight/data/backup/safety_copy.dart';
import 'package:spendlight/data/backup/schemas.dart';
import 'package:spendlight/data/backup/sealed_box.dart';
import 'package:spendlight/data/backup/snapshot.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/updates.dart';
import 'package:spendlight/state/files.dart';
import 'package:spendlight/state/providers.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import '../../../tool/dump_schema_test.dart' show currentSchema;
import '../memory_key_vault.dart';
import '../sample_data.dart';

const quick = PasswordCost(memoryKib: 64, passes: 1);
const password = 'correct horse battery';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await fillSampleWithNewTables(db);
  });
  tearDown(() => db.close());

  Future<Uint8List> backup() async => SealedBox.sealWithPassword(
    (await BackupStore(db).read()).toBytes(),
    password,
    cost: quick,
  );

  Future<Snapshot> open(Uint8List file, [String word = password]) async =>
      Snapshot.fromBytes(await SealedBox.openWithPassword(file, word));

  group('the file', () {
    test('opens with its password and gives everything back', () async {
      final file = await backup();
      final other = AppDatabase(NativeDatabase.memory());
      await BackupStore(other).replaceWith(await open(file));
      expect(await totals(other), await totals(db));
      expect((await SettingsStore(other).look()).trueBlack, isTrue);
      final (before, after) = (
        (await BackupStore(db).read()).tables,
        (await BackupStore(other).read()).tables,
      );
      expect(after, before);
      // Nothing can be lost here without a test noticing.
      expect(before.values.every((rows) => rows.isNotEmpty), isTrue);
      await other.close();
    });

    test('shows nothing readable', () async {
      final text = latin1.decode(await backup());
      for (final secret in ['Rent', 'Dinner', 'INR', 'entries', 'schema']) {
        expect(text.contains(secret), isFalse, reason: secret);
      }
      expect(await backup(), isNot(await backup()));
    });

    test('refuses a wrong password', () async {
      final file = await backup();
      for (final word in ['', 'Correct horse battery', '$password ']) {
        await expectLater(
          open(file, word),
          throwsA(isA<CannotOpenException>()),
        );
      }
    });

    test('refuses any change, wherever it is', () async {
      final file = await backup();
      final step = file.length ~/ 60;
      for (var i = 0; i < file.length; i += step) {
        final changed = Uint8List.fromList(file);
        changed[i] ^= 1;
        await expectLater(open(changed), throwsA(isA<Exception>()));
      }
      for (final length in [0, 5, 13, 40, file.length ~/ 2, file.length - 1]) {
        await expectLater(
          open(Uint8List.sublistView(file, 0, length)),
          throwsA(isA<Exception>()),
          reason: 'cut to $length',
        );
      }
    });

    test('refuses other files and absurd costs', () async {
      Future<void> refuses(List<int> bytes) => expectLater(
        open(Uint8List.fromList(bytes)),
        throwsA(isA<NotABackupException>()),
      );
      await refuses(utf8.encode('date,amount\n2027-01-01,5\n'));
      final header = utf8.encode(
        jsonEncode({
          'kdf': 'argon2id',
          'memory': 1 << 30,
          'passes': 3,
          'salt': base64Encode(List.filled(16, 0)),
          'nonce': base64Encode(List.filled(24, 0)),
        }),
      );
      await refuses([
        ...latin1.encode('SPNDLGHT'),
        1,
        ...[0, 0, 0, header.length],
        ...header,
        ...List.filled(64, 0),
      ]);
    });

    test('refuses more rows than anybody has, or than it says', () {
      Uint8List made(int counted, int rows) {
        final packed = gzip.encode(
          utf8.encode(
            [
              jsonEncode({
                'app': 'spendlight',
                'format': 1,
                'schema': 10,
                'created': '2027-04-12T09:00:00Z',
                'counts': {'entries': counted},
              }),
              for (var i = 0; i < rows; i++) '["entries",{}]',
            ].join('\n'),
          ),
        );
        final bytes = Uint8List(4 + packed.length)
          ..setRange(4, 4 + packed.length, packed);
        ByteData.sublistView(bytes).setUint32(0, packed.length);
        return bytes;
      }

      expect(Snapshot.fromBytes(made(3, 3)).tables['entries'], hasLength(3));
      for (final (counted, rows) in [(500001, 500001), (3, 4), (3, 2)]) {
        expect(
          () => Snapshot.fromBytes(made(counted, rows)),
          throwsA(isA<NotABackupException>()),
        );
      }
    });

    test('opens with the real cost too', () async {
      final file = await SealedBox.sealWithPassword(
        Uint8List.fromList([1, 2, 3]),
        password,
      );
      expect(await SealedBox.openWithPassword(file, password), [1, 2, 3]);
    });

    test('stays readable for good', () async {
      // Made by the first version of this format. If this fails, existing
      // backups can no longer be opened.
      final file = File('test/data/backup/first_format.slbackup');
      if (!file.existsSync()) file.writeAsBytesSync(await backup());
      final other = AppDatabase(NativeDatabase.memory());
      await BackupStore(other).replaceWith(await open(file.readAsBytesSync()));
      final all = await totals(other);
      expect(all, hasLength(2));
      // Pay, bonus, carry-over and the correction from the balance check, which
      // leaves out the money for April's unpaid loan.
      expect('${all.last}', contains('9652395'));
      await other.close();
    });
  });

  group('restoring', () {
    Snapshot changed(
      Snapshot from, {
      int? schema,
      Map<String, List<Map<String, Object?>>> tables = const {},
    }) => Snapshot(
      schema: schema ?? from.schema,
      createdAt: from.createdAt,
      tables: {...from.tables, ...tables},
    );

    Future<void> refusesAndKeeps(Snapshot bad, Matcher error) async {
      final before = await totals(db);
      await expectLater(BackupStore(db).replaceWith(bad), throwsA(error));
      expect(await totals(db), before);
    }

    test('replaces what was there', () async {
      final snapshot = await BackupStore(db).read();
      final other = AppDatabase(NativeDatabase.memory());
      await other
          .into(other.settings)
          .insert(SettingsCompanion.insert(key: 'hideAmounts', value: 'true'));
      await BackupStore(other).replaceWith(snapshot);
      expect(await SettingsStore(other).watchHideAmounts().first, isFalse);
      expect(await totals(other), await totals(db));
      await other.close();
    });

    test('an answer about updates on this phone stays', () async {
      await SettingsStore(db).setUpdates(true);
      final snapshot = await BackupStore(db).read();
      final other = AppDatabase(NativeDatabase.memory());
      final settings = SettingsStore(other);

      // Nobody was asked here yet, so the one of the backup counts.
      await BackupStore(other).replaceWith(snapshot);
      expect(await settings.updates(), isTrue);

      await settings.setUpdates(false);
      final skipped = AppVersion.tryParse('1.2.0')!;
      await settings.changeUpdateMemory((memory) => memory.skipping(skipped));
      await BackupStore(other).replaceWith(snapshot);
      expect(await settings.updates(), isFalse);
      expect((await settings.updateMemory()).skipped, skipped);
      expect(await totals(other), await totals(db));
      await other.close();
    });

    test('what the home screen shows is decided on each phone', () async {
      await SettingsStore(db).setHomeAmounts(true);
      final snapshot = await BackupStore(db).read();
      final other = AppDatabase(NativeDatabase.memory());
      final settings = SettingsStore(other);
      // A Yes on one phone is none on another.
      await BackupStore(other).replaceWith(snapshot);
      expect(await settings.watchHomeAmounts().first, isFalse);
      await settings.setHomeAmounts(true);
      await BackupStore(other).replaceWith(snapshot);
      expect(await settings.watchHomeAmounts().first, isTrue);
      await other.close();
    });

    test('a bad row anywhere changes nothing here', () async {
      final good = await BackupStore(db).read();
      Map<String, Object?> entry(Map<String, Object?> change) => {
        ...good.tables['entries']!.first,
        ...change,
      };
      final notOurs = isA<NotABackupException>();
      for (final change in <Map<String, Object?>>[
        {'amount': -5},
        {'amount': 'much'},
        {'category_id': 'nowhere'},
        {'month_id': '1999-01'},
        {'day': 'yesterday'},
        {'kind': 'theft'},
        {'unknown': 1},
        {'id") VALUES (1); DROP TABLE entries; --': 1},
      ]) {
        await refusesAndKeeps(
          changed(
            good,
            tables: {
              'entries': [entry(change)],
            },
          ),
          notOurs,
        );
      }
      for (final (table, change) in <(String, Map<String, Object?>)>[
        ('fixed_series', {'repeat': 'daily'}),
        ('fixed_series', {'every': 0}),
        ('fixed_series', {'first_due': 'soon'}),
        ('loans', {'rate': 10001}),
        ('loans', {'payment': 0}),
        ('loans', {'series_id': 'nowhere'}),
        ('people', {'name': null}),
        ('debt_moves', {'amount': 0}),
        ('debt_moves', {'kind': 'stolen'}),
        ('debt_moves', {'person_id': 'nobody'}),
        ('occasions', {'budget': 0}),
        ('occasion_items', {'occasion_id': 'nowhere'}),
      ]) {
        final [first, ...others] = good.tables[table]!;
        await refusesAndKeeps(
          changed(
            good,
            tables: {
              table: [
                {...first, ...change},
                ...others,
              ],
            },
          ),
          notOurs,
        );
      }
      await refusesAndKeeps(
        changed(good, tables: {'sqlite_master': []}),
        notOurs,
      );
      await refusesAndKeeps(
        changed(
          good,
          tables: {
            'settings': [
              {'key': 'monthStarts', 'value': '[{"from":"x"}]'},
            ],
          },
        ),
        notOurs,
      );
    });

    for (final version in backupSchemas.keys) {
      if (version == AppDatabase.currentVersion) continue;
      test('a backup from version $version comes back whole', () async {
        final raw = sqlite.sqlite3.openInMemory();
        addTearDown(raw.close);
        backupSchemas[version]!.forEach(raw.execute);
        // Without the later columns, as that version kept it.
        final now = await BackupStore(db).read();
        final tables = <String, List<Map<String, Object?>>>{};
        for (final table in raw.select(
          "SELECT name FROM sqlite_master WHERE type = 'table'",
        )) {
          final name = table['name'] as String;
          final columns = {
            for (final column in raw.select('PRAGMA table_info("$name")'))
              column['name'],
          };
          tables[name] = [
            for (final row in now.tables[name]!)
              {
                for (final MapEntry(:key, :value) in row.entries)
                  if (columns.contains(key)) key: value,
              },
          ];
        }
        expect(tables.keys, isNot(contains('members')));
        // What makes the sums there, without what only came later.
        if (version < 10) await db.customStatement('DELETE FROM debt_moves');
        if (version < 7) {
          await db.customStatement('DELETE FROM goal_moves');
          await db.customStatement(
            'UPDATE entries SET goal_id = NULL, from_goal = 0',
          );
          await db.customStatement(
            'UPDATE fixed_items SET goal_id = NULL, from_goal = 0',
          );
          await db.customStatement('DELETE FROM goals');
        }
        final expected = await totals(db);

        // The phone has loans and people, which go with everything else.
        final other = AppDatabase(NativeDatabase.memory());
        addTearDown(other.close);
        await fillSampleWithNewTables(other);
        await BackupStore(other).replaceWith(
          Snapshot(schema: version, createdAt: now.createdAt, tables: tables),
        );
        expect(await totals(other), expected);
        final restored = (await BackupStore(other).read()).tables;
        for (final name in [
          if (version < 10) ...[
            'loans',
            'people',
            'debt_moves',
            'occasions',
            'occasion_items',
          ],
          'members',
        ]) {
          expect(restored[name], isEmpty, reason: name);
        }
        if (version == 10) return;
        expect(
          restored['fixed_series']!.map(
            (row) => (row['repeat'], row['every'], row['first_due']),
          ),
          everyElement(('month', 1, null)),
        );
      });
    }

    test('a backup from a newer version is not guessed at', () async {
      final good = await BackupStore(db).read();
      await refusesAndKeeps(
        changed(good, schema: good.schema + 1),
        isA<NewerBackupException>(),
      );
    });

    test('a failure halfway leaves everything as it was', () async {
      final good = await BackupStore(db).read();
      await db.customStatement(
        'CREATE TRIGGER stop BEFORE INSERT ON balance_checks BEGIN '
        "SELECT RAISE(ABORT, 'disk full'); END",
      );
      final before = await totals(db);
      await expectLater(BackupStore(db).replaceWith(good), throwsA(anything));
      expect(await totals(db), before);
    });

    test('open pages see the restored data', () async {
      final snapshot = await BackupStore(db).read();
      final other = AppDatabase(NativeDatabase.memory());
      final themes = SettingsStore(other).watchLook().map((l) => l.trueBlack);
      final seen = expectLater(themes, emitsInOrder([false, true]));
      await pumpEventQueue();
      await BackupStore(other).replaceWith(snapshot);
      await seen;
      await other.close();
    });
  });

  test('the tables of this version are kept for later versions', () async {
    // Fails after the tables change: run tool/dump_schema_test.dart.
    expect(backupSchemas[db.schemaVersion], await currentSchema(db));
  });

  group('on the phone', () {
    late Directory folder;
    late MemoryKeyVault vault;

    setUp(() async {
      folder = await Directory.systemTemp.createTemp('spendlight_safety');
      vault = MemoryKeyVault();
    });
    tearDown(() => folder.delete(recursive: true));

    test('every restore keeps its own way back', () async {
      final copies = SafetyCopies(folder, vault);
      expect(await copies.list(), isEmpty);
      final first = await copies.save(await BackupStore(db).read());
      final expected = await totals(db);
      final other = AppDatabase(NativeDatabase.memory());
      final second = await copies.save(await BackupStore(other).read());
      expect((await copies.list()).map((c) => c.id).toSet(), {first, second});

      await BackupStore(other).replaceWith(await copies.load(first));
      expect(await totals(other), expected);
      await other.close();
      await copies.delete(first);
      expect((await copies.list()).single.id, second);
      await copies.delete(second);
      expect(folder.listSync(), isEmpty);
      expect(vault.secrets, isEmpty);
    });

    test('a copy that broke off leaves nothing behind', () async {
      final missing = Directory('${folder.path}/missing');
      await expectLater(
        SafetyCopies(missing, vault).save(await BackupStore(db).read()),
        throwsA(isA<FileSystemException>()),
      );
      expect(vault.secrets, isEmpty);

      // The app was closed in the middle of it.
      final copies = SafetyCopies(folder, vault);
      final id = await copies.save(await BackupStore(db).read());
      final left = (folder.listSync().single as File).renameSync(
        '${folder.path}/before_restore_$id.bin.tmp',
      );
      expect(await copies.list(), isEmpty);
      // It might still be at it.
      expect(left.existsSync(), isTrue);
      left.setLastModifiedSync(
        DateTime.now().subtract(const Duration(days: 2)),
      );
      expect(await copies.list(), isEmpty);
      expect(folder.listSync(), isEmpty);
      expect(vault.secrets, isEmpty);
    });

    test('only a restore that happened can be undone', () async {
      final container = ProviderContainer(
        overrides: [
          backupStoreProvider.overrideWithValue(BackupStore(db)),
          settingsStoreProvider.overrideWithValue(SettingsStore(db)),
          safetyCopyProvider.overrideWith(
            (ref) async => SafetyCopies(folder, vault),
          ),
        ],
      );
      addTearDown(container.dispose);
      final good = await BackupStore(db).read();
      final before = await totals(db);
      await db.customStatement(
        'CREATE TRIGGER stop BEFORE INSERT ON balance_checks BEGIN '
        "SELECT RAISE(ABORT, 'disk full'); END",
      );
      await expectLater(
        restore(container, good, hasData: true),
        throwsA(anything),
      );
      expect(await totals(db), before);
      expect(folder.listSync(), isEmpty);
      expect(vault.secrets, isEmpty);

      await db.customStatement('DROP TRIGGER stop');
      await restore(container, good, hasData: true);
      expect(await SafetyCopies(folder, vault).list(), hasLength(1));
    });

    test('an old copy is not kept forever', () async {
      final copies = SafetyCopies(folder, vault);
      await copies.save(await BackupStore(db).read());
      (folder.listSync().single as File).setLastModifiedSync(
        DateTime.now().subtract(const Duration(days: 31)),
      );
      expect(await copies.list(), isEmpty);
      expect(folder.listSync(), isEmpty);
      expect(vault.secrets, isEmpty);
    });

    test('decades of entries are replaced quickly', () async {
      await db.batch((batch) {
        for (var i = 0; i < 24000; i++) {
          batch.customStatement(
            'INSERT INTO entries (id, month_id, kind, amount, day, '
            "category_id, created_at, updated_at) VALUES (?, '2027-04', "
            "'expense', 5, '2027-05-01', 'builtin-fun', 1, 1)",
            ['n$i'],
          );
        }
      });
      final snapshot = await BackupStore(db).read();
      final watch = Stopwatch()..start();
      await BackupStore(db).replaceWith(snapshot);
      expect(watch.elapsed, lessThan(const Duration(seconds: 8)));
      // The index that makes it quick is not left behind.
      expect(
        await db
            .customSelect(
              "SELECT 1 FROM sqlite_master WHERE name LIKE 'temporary%'",
            )
            .get(),
        isEmpty,
      );
    });

    test('an upgrade first keeps an encrypted copy, for a week', () async {
      final home = DatabaseHome(folder, vault);
      Future<void> openAndClose({int? thenVersion}) async {
        final opened = await home.open() as DatabaseOpened;
        if (thenVersion != null) {
          // As a database from an older version, without its changes undone.
          await opened.database.customStatement(
            'PRAGMA user_version = $thenVersion',
          );
        }
        await opened.database.close();
      }

      List<File> copies() => folder
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.before'))
          .toList();

      await openAndClose(thenVersion: 5);
      expect(copies(), isEmpty);
      // The upgrade fails, because its columns are there already.
      expect(await home.open(), isA<DatabaseUnreadable>());
      expect(copies(), hasLength(1));
      final text = latin1.decode(copies().single.readAsBytesSync());
      expect(text.contains('CREATE TABLE'), isFalse);
      expect(copies().single.lengthSync(), greaterThan(4096));
    });
  });
}
