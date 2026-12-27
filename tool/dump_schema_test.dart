/// Writes the tables of the current version into lib/data/backup/schemas.dart
/// and test/data/schemas. Run it after changing the tables:
/// flutter test tool/dump_schema_test.dart
library;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/backup/schemas.dart';
import 'package:spendlight/data/db/app_database.dart';

void main() => test('write the current tables', () async {
  final db = AppDatabase(NativeDatabase.memory());
  final version = db.schemaVersion;
  final statements = await currentSchema(db);
  await db.close();

  final all = {...backupSchemas, version: statements};
  final code = File('lib/data/backup/schemas.dart');
  final start = code.readAsStringSync().split('const backupSchemas').first;
  code.writeAsStringSync(
    '${start}const backupSchemas = <int, List<String>>{\n'
    '${[for (final MapEntry(:key, :value) in all.entries) '  $key: [\n${value.map((s) => "    r'''$s''',\n").join()}  ],\n'].join()}'
    '};\n',
  );
  File('test/data/schemas/v$version.sql')
      .writeAsStringSync(statements.map((s) => '$s;\n').join());
});

Future<List<String>> currentSchema(AppDatabase db) async => [
  for (final row
      in await db
          .customSelect(
            'SELECT sql FROM sqlite_master WHERE sql IS NOT NULL '
            "AND name NOT LIKE 'sqlite_%' ORDER BY rowid",
          )
          .get())
    row.read<String>('sql'),
];
