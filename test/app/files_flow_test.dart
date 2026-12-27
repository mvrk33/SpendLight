import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/backup/sealed_box.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/calendar.dart';

import '../data/memory_key_vault.dart';
import '../data/sample_data.dart';
import 'pump_app.dart';

const password = 'several unrelated words';

void main() {
  late FakeFiles files;
  late MemoryKeyVault vault;
  late Directory folder;

  setUp(() {
    files = FakeFiles();
    vault = MemoryKeyVault();
    folder = Directory.systemTemp.createTempSync('spendlight_files');
  });
  tearDown(() => folder.deleteSync(recursive: true));

  Future<void> open(
    WidgetTester tester,
    AppDatabase db, {
    bool isSetUp = true,
    double textScale = 1,
  }) => pumpApp(
    tester,
    DatabaseOpened(db, isNew: !isSetUp),
    files: files,
    vault: vault,
    safetyFolder: folder,
    isSetUp: isSetUp,
    textScale: textScale,
  );

  bool shows(String text) => find.textContaining(text).evaluate().isNotEmpty;

  Future<void> tapText(WidgetTester tester, String text) =>
      reachAndTap(tester, find.text(text));

  /// For buttons whose work happens elsewhere while a progress bar moves.
  Future<void> start(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).hitTestable().last);
    await tester.pump();
  }

  Future<void> openFiles(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Backup and files');
  }

  Future<Uint8List> makeBackup(WidgetTester tester, AppDatabase db) async {
    await open(tester, db);
    await openFiles(tester);
    await tapText(tester, 'Save a backup file');
    // Whoever has the file can try every date of birth.
    await tester.enterText(find.byType(TextFormField).first, '01011990');
    await tester.enterText(find.byType(TextFormField).last, 'other');
    await tester.tap(find.widgetWithText(FilledButton, 'Save a backup file'));
    await tester.pumpAndSettle();
    expect(find.textContaining('not only numbers'), findsOneWidget);
    expect(find.text('The two passwords are different'), findsOneWidget);
    expect(files.saved, isEmpty);

    await tester.enterText(find.byType(TextFormField).first, password);
    await tester.enterText(find.byType(TextFormField).last, password);
    await tester.tap(find.widgetWithText(FilledButton, 'Save a backup file'));
    await tester.pump();
    await settleForReal(tester, () => shows('Backup saved'));
    expect(find.textContaining('Backup saved'), findsOneWidget);
    return files.saved.values.single;
  }

  testWidgets('a new phone gets everything back from a file', (tester) async {
    final old = memoryDatabase();
    await whilePumping(tester, fillSample(old));
    final backup = await makeBackup(tester, old);
    final expected = await whilePumping(tester, totals(old));
    await tester.pumpWidget(const SizedBox());

    final db = memoryDatabase();
    await open(tester, db, isSetUp: false);
    await tapText(tester, 'I have a backup');
    files.next = (name: 'my.slbackup', bytes: backup);
    await tapText(tester, 'Choose a file');

    await tester.enterText(find.byType(TextField), 'wrong password');
    await start(tester, 'Open');
    await settleForReal(tester, () => shows('does not open this file'));
    expect(find.textContaining('does not open this file'), findsOneWidget);

    await tester.enterText(find.byType(TextField), password);
    await start(tester, 'Open');
    await settleForReal(tester, () => shows('In this backup'));
    expect(find.textContaining('2 months'), findsOneWidget);
    // Nothing is changed by looking.
    expect(await db.select(db.entries).get(), isEmpty);
    await start(tester, 'Restore');
    await settleForReal(tester, () => shows('April 2027'));
    expect(find.text('Backup restored'), findsOneWidget);
    expect(await whilePumping(tester, totals(db)), expected);
    // There was nothing to go back to.
    expect(folder.listSync(), isEmpty);
  });

  testWidgets('a restore over existing data can be undone', (tester) async {
    final old = memoryDatabase();
    await whilePumping(tester, fillSample(old));
    final backup = await makeBackup(tester, old);
    await tester.pumpWidget(const SizedBox());

    final db = memoryDatabase();
    final calendar = MonthCalendar(const StartDay(1));
    await LedgerStore(db).addEntry(
      amount: 777700,
      day: testToday,
      calendar: calendar,
      categoryId: 'builtin-fun',
      note: 'Only here',
    );
    await open(tester, db);
    await openFiles(tester);
    expect(find.textContaining('Undo the restore of'), findsNothing);
    files.next = (name: 'my.slbackup', bytes: backup);
    await tapText(tester, 'Check or restore a file');
    await tapText(tester, 'Choose a file');
    await tester.enterText(find.byType(TextField), password);
    await start(tester, 'Open');
    await settleForReal(tester, () => shows('On this phone now'));
    expect(find.textContaining('undo it for 30 days'), findsOneWidget);
    await start(tester, 'Restore');
    await settleForReal(tester, () => shows('Undo the restore of'));
    expect(
      (await db.select(db.entries).get()).any((e) => e.note == 'Only here'),
      isFalse,
    );

    await reachAndTap(tester, find.textContaining('Undo the restore of'));
    await start(tester, 'Undo the last restore');
    await settleForReal(tester, () => shows('Restore undone'));
    expect((await db.select(db.entries).get()).single.note, 'Only here');
    expect(find.textContaining('Undo the restore of'), findsNothing);
  });

  testWidgets('other files are refused politely', (tester) async {
    await open(tester, memoryDatabase());
    await openFiles(tester);
    files.next = (
      name: 'photo.jpg',
      bytes: Uint8List.fromList(List.filled(900, 7)),
    );
    await tapText(tester, 'Check or restore a file');
    await tapText(tester, 'Choose a file');
    expect(find.textContaining('not a complete Spendlight'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tapText(tester, 'Import a CSV file');
    await tapText(tester, 'Choose a file');
    expect(find.textContaining('could not be read as a CSV'), findsOneWidget);
  });

  testWidgets('exporting warns first and can be imported again', (
    tester,
  ) async {
    final db = memoryDatabase();
    await whilePumping(tester, fillSample(db));
    await open(tester, db);
    await openFiles(tester);
    await tapText(tester, 'Export as CSV');
    expect(find.textContaining('not encrypted'), findsOneWidget);
    expect(files.saved, isEmpty);
    await start(tester, 'Export as CSV');
    await settleForReal(tester, () => shows('File saved'));
    expect(find.text('File saved'), findsOneWidget);
    final bytes = files.saved.values.single;
    expect(utf8.decode(bytes), contains('Rent'));

    files.next = (name: 'a.csv', bytes: bytes);
    await tapText(tester, 'Import a CSV file');
    await tapText(tester, 'Choose a file');
    expect(find.textContaining('exported from Spendlight'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Import a CSV file'));
    await tester.pump();
    await settleForReal(tester, () => shows('0 added'));
    expect(find.textContaining('0 added'), findsOneWidget);
  });

  testWidgets('a bank file is understood, shown, imported and undone', (
    tester,
  ) async {
    final db = memoryDatabase();
    await open(tester, db);
    await openFiles(tester);
    files.next = (
      name: 'bank.csv',
      bytes: Uint8List.fromList(
        utf8.encode(
          'Buchungsdatum;Details;Betrag\n'
          '13.04.2027;Supermarket;-1.250,50\n'
          '14.04.2027;Salary;30.000,00\n'
          'bald;?;-5,00\n',
        ),
      ),
    );
    await tapText(tester, 'Import a CSV file');
    await tapText(tester, 'Choose a file');
    await tester.scrollUntilVisible(find.text('Import 2 entries'), 200);
    expect(
      find.bySemanticsLabel('2 to import, 0 already here, 1 unreadable'),
      findsOneWidget,
    );
    expect(find.text('Line 4: no readable date'), findsOneWidget);
    expect(find.text('₹1,250.50'), findsOneWidget);
    expect(find.text('+₹30,000'), findsOneWidget);
    expect(await db.select(db.entries).get(), isEmpty);
    await tapText(tester, 'Import 2 entries');
    expect(await db.select(db.entries).get(), hasLength(2));
    await tapText(tester, 'Undo');
    final left = await db.select(db.entries).get();
    expect(left.every((e) => e.deletedAt != null), isTrue);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('file screens are accessible at ${scale}x text', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await open(tester, memoryDatabase(), textScale: scale);
      await openFiles(tester);
      await expectAccessible(tester);
      await tapText(tester, 'Save a backup file');
      await expectAccessible(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();
      files.next = (
        name: 'a.csv',
        bytes: Uint8List.fromList(
          utf8.encode('date,amount\n1/2/2027,-5\n2/2/2027,-6\n'),
        ),
      );
      await tapText(tester, 'Import a CSV file');
      await tapText(tester, 'Choose a file');
      await expectAccessible(tester);
      handle.dispose();
    });
  }

  for (final (name, size, scale) in [
    ('the smallest phone with large text', const Size(320, 640), 2.0),
    ('a phone on its side', const Size(640, 360), 1.0),
    ('a tablet', const Size(1000, 760), 1.0),
  ]) {
    testWidgets('everything can be reached on $name', (tester) async {
      final db = memoryDatabase();
      await whilePumping(tester, fillSample(db));
      await pumpApp(
        tester,
        DatabaseOpened(db, isNew: false),
        files: files,
        vault: vault,
        safetyFolder: folder,
        textScale: scale,
        size: size * 2.625,
      );
      await openFiles(tester);
      await tapText(tester, 'Save a backup file');
      final fields = find.byType(TextFormField, skipOffstage: false);
      await tester.ensureVisible(fields.first);
      await tester.pumpAndSettle();
      await tester.enterText(fields.first, password);
      await reachAndTap(tester, find.byType(FilledButton));
      expect(find.text('The two passwords are different'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tapText(tester, 'Check or restore a file');
      files.next = (
        name: 'a-backup-with-quite-a-long-name-2027-04-12.slbackup',
        bytes: await tester.runAsync(
          () => SealedBox.sealWithPassword(
            Uint8List(20),
            password,
            cost: const PasswordCost(memoryKib: 64, passes: 1),
          ),
        ) as Uint8List,
      );
      await tapText(tester, 'Choose a file');
      await reachAndTap(tester, find.text('Choose another file'));
      await tester.pageBack();
      await tester.pumpAndSettle();

      files.next = (
        name: 'bank.csv',
        bytes: Uint8List.fromList(
          utf8.encode(
            'Date;Details;Betrag\n'
            '13.04.2027;A shop with quite a long name;-12.34.567,50\n'
            '14.04.2027;Salary;1.030.000,00\n'
            'bald;?;-5,00\n',
          ),
        ),
      );
      await tapText(tester, 'Import a CSV file');
      await tapText(tester, 'Choose a file');
      await reachAndTap(tester, find.byType(Switch));
      await reachAndTap(tester, find.textContaining('Import '));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('columns that were guessed wrong can be changed', (tester) async {
    await open(tester, memoryDatabase());
    await openFiles(tester);
    files.next = (
      name: 'a.csv',
      bytes: Uint8List.fromList(
        utf8.encode('Date,Text,Amount\n13/04/2027,Tea,-20\n'),
      ),
    );
    await tapText(tester, 'Import a CSV file');
    await tapText(tester, 'Choose a file');
    expect(find.text('Import 1 entry'), findsOneWidget);
    // The date column, which comes first.
    await reachAndTap(tester, find.text('Date').last);
    await tapText(tester, 'Not in this file');
    expect(find.textContaining('to go on'), findsOneWidget);
    expect(find.textContaining('Import 1'), findsNothing);
  });

  testWidgets('erasing says what stays and wants the word', (tester) async {
    final handle = tester.ensureSemantics();
    final app = await pumpApp(tester, await openedDatabase());
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Delete everything');
    expect(find.textContaining('cannot be undone'), findsOneWidget);
    expect(find.textContaining('stay where they are'), findsOneWidget);
    await expectAccessible(tester);
    final button = find.widgetWithText(FilledButton, 'Delete everything');
    await tester.enterText(find.byType(TextField), 'delete');
    await tester.pump();
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(app.erasures, 0);
    await tester.enterText(find.byType(TextField), 'DELETE');
    await tester.pumpAndSettle();
    await expectAccessible(tester);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(app.erasures, 1);
    handle.dispose();
  });

  test('the sample is what the other tests think it is', () async {
    final db = AppDatabase(NativeDatabase.memory());
    await fillSample(db);
    expect(await totals(db), hasLength(2));
    await db.close();
  });
}
