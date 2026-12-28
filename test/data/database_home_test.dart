import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/db/encrypted_database.dart';
import 'package:spendlight/data/security/key_vault.dart';

import 'memory_key_vault.dart';
import 'sample_data.dart';

const secret = 'rent-to-a-very-private-landlord';

void main() {
  late Directory folder;
  late MemoryKeyVault vault;
  late DatabaseHome home;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('spendlight_test');
    vault = MemoryKeyVault();
    home = DatabaseHome(folder, vault);
  });
  tearDown(() => folder.delete(recursive: true));

  List<File> files() => folder.listSync().whereType<File>().toList();

  Future<void> createWithSecret() async {
    final opened = await home.open() as DatabaseOpened;
    expect(opened.isNew, isTrue);
    await opened.database
        .into(opened.database.settings)
        .insert(SettingsCompanion.insert(key: 'note', value: secret));
    // Checked while open too, so the write-ahead log is included.
    for (final file in files()) {
      final text = latin1.decode(file.readAsBytesSync());
      expect(text.contains(secret), isFalse, reason: file.path);
      expect(text.contains('SQLite format 3'), isFalse, reason: file.path);
      expect(text.contains('CREATE TABLE'), isFalse, reason: file.path);
    }
    await opened.database.close();
  }

  Future<String?> readSecret(OpenResult result) async {
    final database = (result as DatabaseOpened).database;
    final row = await database.select(database.settings).getSingleOrNull();
    await database.close();
    return row?.value;
  }

  test('nothing readable is written, and the data survives', () async {
    await createWithSecret();
    final again = await home.open();
    expect((again as DatabaseOpened).isNew, isFalse);
    expect(await readSecret(again), secret);
  });

  test('a wrong key is refused and changes nothing', () async {
    await createWithSecret();
    final name = vault.secrets.keys.single;
    final rightKey = vault.secrets[name]!;
    final before = files().single.readAsBytesSync();

    vault.secrets[name] = Uint8List(32);
    final result = await home.open();
    expect((result as DatabaseUnreadable).reason, UnreadableReason.damaged);
    expect(files().single.readAsBytesSync(), before);

    vault.secrets[name] = rightKey;
    expect(await readSecret(await home.open()), secret);
  });

  test('a failing Keystore never costs the data', () async {
    await createWithSecret();
    for (final (problem, reason) in [
      (KeyVaultProblem.keyLost, UnreadableReason.keyMissing),
      (KeyVaultProblem.unreadable, UnreadableReason.damaged),
      (KeyVaultProblem.unavailable, UnreadableReason.keyUnavailable),
    ]) {
      vault.failure = problem;
      final result = await home.open();
      expect((result as DatabaseUnreadable).reason, reason);
    }
    vault.failure = null;
    expect(await readSecret(await home.open()), secret);
  });

  test('a missing key is reported, not treated as a new install', () async {
    await createWithSecret();
    vault.secrets.clear();
    final result = await home.open();
    expect((result as DatabaseUnreadable).reason, UnreadableReason.keyMissing);
    expect(files(), hasLength(1));
  });

  test('starting fresh keeps the old database and its key', () async {
    await createWithSecret();
    final oldKey = vault.secrets.keys.single;
    final fresh = await home.startFresh();
    expect(await readSecret(fresh), isNull);
    expect(
      files().where((f) => p.basename(f.path).startsWith('unreadable_')),
      hasLength(1),
    );
    expect(vault.secrets.keys, contains(oldKey));
    expect(vault.secrets, hasLength(2));

    // Opening again must not clear the key of the database set aside.
    expect(await readSecret(await home.open()), isNull);
    expect(vault.secrets.keys, contains(oldKey));
  });

  test('keys left over from a removed app are cleared', () async {
    vault.secrets['dbkey_old'] = Uint8List(32);
    vault.secrets['pin'] = Uint8List(4);
    final opened = await home.open() as DatabaseOpened;
    await opened.database.close();
    expect(vault.secrets.keys, isNot(contains('dbkey_old')));
    expect(vault.secrets.keys, contains('pin'));
  });

  test('data from a newer app version is refused, not changed', () async {
    await createWithSecret();
    final opened = await home.open() as DatabaseOpened;
    await opened.database.customStatement('PRAGMA user_version = 99');
    await opened.database.close();

    for (var attempt = 0; attempt < 2; attempt++) {
      final result = await home.open();
      expect(
        (result as DatabaseUnreadable).reason,
        UnreadableReason.newerVersion,
      );
    }
  });

  test('starting fresh works after the key is lost', () async {
    await createWithSecret();
    vault.failure = KeyVaultProblem.keyLost;
    expect(await home.open(), isA<DatabaseUnreadable>());
    final fresh = await home.startFresh();
    expect(await readSecret(fresh), isNull);
  });

  test('a failed fresh start leaves everything where it was', () async {
    await createWithSecret();
    vault.cannotStore = true;
    await expectLater(home.startFresh(), throwsA(isA<KeyVaultException>()));
    vault.cannotStore = false;
    expect(await readSecret(await home.open()), secret);
  });

  test('a crash while setting data aside keeps its parts together', () async {
    await createWithSecret();
    final file = files().single;
    final id = p.basenameWithoutExtension(file.path).split('_').last;
    // As left by a crash straight after the database itself was renamed.
    File('${file.path}-wal').writeAsStringSync('recent changes');
    file.renameSync(p.join(folder.path, 'unreadable_$id.db'));

    final next = await home.open() as DatabaseOpened;
    await next.database.close();
    expect(
      File(p.join(folder.path, 'unreadable_$id.db-wal')).readAsStringSync(),
      'recent changes',
    );
    expect(vault.secrets.keys, contains('dbkey_$id'));
  });

  test('an error about a damaged file does not contain the key', () async {
    await createWithSecret();
    final key = databaseKeyHex(vault.secrets.values.single);
    files().single.writeAsBytesSync([1, 2, 3]);
    final result = await home.open() as DatabaseUnreadable;
    expect(result.reason, UnreadableReason.damaged);
    expect('${result.error}'.contains(key.substring(0, 16)), isFalse);
  });

  test('erasing leaves no file and no secret', () async {
    await createWithSecret();
    vault.secrets['lock'] = Uint8List(4);
    expect(await home.hasDatabase(), isTrue);
    await home.eraseEverything();
    expect(folder.existsSync(), isFalse);
    expect(vault.secrets, isEmpty);
    expect(await home.hasDatabase(), isFalse);
    expect(await readSecret(await home.open()), isNull);
  });

  test('erasing takes every table with it', () async {
    final opened = await home.open() as DatabaseOpened;
    await fillSampleWithNewTables(opened.database);
    await opened.database.close();
    await home.eraseEverything();
    final fresh = (await home.open() as DatabaseOpened).database;
    for (final table in fresh.allTables) {
      if (table == fresh.categories) continue;
      expect(
        await fresh.select(table).get(),
        isEmpty,
        reason: table.actualTableName,
      );
    }
    await fresh.close();
  });

  test('a full phone is not taken for damaged data', () async {
    await createWithSecret();
    final opened = await home.open() as DatabaseOpened;
    await opened.database.customStatement('PRAGMA user_version = 8');
    await opened.database.close();
    // The copy before an upgrade cannot be written.
    final file = files().singleWhere((f) => f.path.endsWith('.db'));
    final inTheWay = Directory('${file.path}.before.tmp')..createSync();
    final result = await home.open();
    expect((result as DatabaseUnreadable).reason, UnreadableReason.noRoom);
    inTheWay.deleteSync();
  });

  test('tells a full phone from damaged data', () {
    for (final (code, isPhone) in [
      (13, true),
      (14, true),
      (5, true),
      (778, true),
      (4874, true),
      (11, false),
      (26, false),
      (266, false),
      (10, false),
    ]) {
      expect(
        DatabaseHome.isPhoneAtFault('Remote: SqliteException($code): while'),
        isPhone,
        reason: '$code',
      );
    }
  });

  test('the folder is left out of the backups of the phone', () async {
    final kept = <String>[];
    final own = DatabaseHome(
      folder,
      vault,
      keepOffBackups: (directory) async {
        kept.add(directory.path);
        throw StateError('not allowed');
      },
    );
    final opened = await own.open() as DatabaseOpened;
    await opened.database.close();
    expect(kept, [folder.path]);
  });
}
