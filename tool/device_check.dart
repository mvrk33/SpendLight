/// Checks on a real device, in a release build, what tests on a computer cannot.
///
/// Build with `-t tool/device_check.dart`, start it, and read the lines that
/// begin with CHECK in the device log. It erases keys, so it must be built with
/// `-P checkApp=true`, which makes it a separate app. See docs/testing.md.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/security/key_vault.dart';

// The device log is the only output of this program.
// ignore_for_file: avoid_print

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ColoredBox(color: Color(0xFF0C1422)));

  var failures = 0;
  Future<void> check(String name, Future<String> Function() body) async {
    try {
      print('CHECK PASS $name: ${await body()}');
    } catch (e) {
      failures++;
      print('CHECK FAIL $name: $e');
    }
  }

  void require(bool condition, String message) {
    if (!condition) throw StateError(message);
  }

  const vault = PlatformKeyVault();
  final support = await getApplicationSupportDirectory();
  if (await Directory(p.join(support.path, 'data')).exists()) {
    print('CHECK FAIL refused: this app holds real data');
    return;
  }
  final folder = Directory(p.join(support.path, 'device_check'));
  if (await folder.exists()) await folder.delete(recursive: true);
  final home = DatabaseHome(folder, vault);
  const secret = 'device-check-secret-text';

  await check('encrypted database', () async {
    final opened = await home.open() as DatabaseOpened;
    await opened.database
        .into(opened.database.settings)
        .insert(SettingsCompanion.insert(key: 'k', value: secret));
    for (final file in folder.listSync().whereType<File>()) {
      final text = latin1.decode(await file.readAsBytes());
      require(!text.contains('SQLite format 3'), 'plain header');
      require(!text.contains(secret), 'readable text');
    }
    await opened.database.close();

    final again = await home.open() as DatabaseOpened;
    final row = await again.database
        .select(again.database.settings)
        .getSingle();
    await again.database.close();
    require(row.value == secret, 'value changed');
    return 'no readable text, value survives reopening';
  });

  await check('wrong key refused', () async {
    final name = (await vault.names()).firstWhere((n) => n.startsWith('dbkey'));
    final key = (await vault.read(name))!;
    await vault.put(name, Uint8List(32));
    final wrong = await home.open();
    require(wrong is DatabaseUnreadable, 'opened with a wrong key');
    await vault.put(name, key);
    final right = await home.open() as DatabaseOpened;
    await right.database.close();
    return 'refused, then opened with the right key';
  });

  await check('open time', () async {
    final watch = Stopwatch()..start();
    final opened = await home.open() as DatabaseOpened;
    final elapsed = watch.elapsedMilliseconds;
    await opened.database.close();
    return '$elapsed ms';
  });

  for (final (label, kib, passes) in [
    ('PIN, 19 MiB x2', 19 * 1024, 2),
    ('file password, 64 MiB x3', 64 * 1024, 3),
  ]) {
    await check('Argon2id $label', () async {
      final watch = Stopwatch()..start();
      await Argon2id(
        memory: kib,
        iterations: passes,
        parallelism: 1,
        hashLength: 32,
      ).deriveKey(
        secretKey: SecretKey(utf8.encode('123456')),
        nonce: List.generate(16, (_) => Random.secure().nextInt(256)),
      );
      return '${watch.elapsedMilliseconds} ms';
    });
  }

  await folder.delete(recursive: true);
  for (final name in await vault.names()) {
    await vault.delete(name);
  }
  print('CHECK DONE failures=$failures');
}
