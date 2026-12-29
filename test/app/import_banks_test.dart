import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';

import '../data/memory_key_vault.dart';
import 'pump_app.dart';

/// Files as banks write them, all made up.
void main() {
  late Directory folder;
  setUp(() => folder = Directory.systemTemp.createTempSync('r2files'));
  tearDown(() => folder.deleteSync(recursive: true));

  final button = find.byWidgetPredicate(
    (w) => w is Text && RegExp(r'^Import \d+ entr').hasMatch(w.data ?? ''),
  );

  Future<AppDatabase> pick(WidgetTester tester, String csv) async {
    final db = memoryDatabase();
    final files = FakeFiles();
    await pumpApp(
      tester,
      DatabaseOpened(db, isNew: false),
      files: files,
      vault: MemoryKeyVault(),
      safetyFolder: folder,
    );
    await openMore(tester);
    await reachAndTap(tester, find.text('Backup and files'));
    files.next = (name: 'b.csv', bytes: Uint8List.fromList(utf8.encode(csv)));
    await reachAndTap(tester, find.text('Import a CSV file'));
    await reachAndTap(tester, find.text('Choose a file'));
    return db;
  }

  void rows(String name, String csv, List<String> expected) =>
      testWidgets(name, (tester) async {
        final db = await pick(tester, csv);
        if (button.evaluate().isNotEmpty) {
          await tester.tap(button.last);
          await tester.pumpAndSettle();
        }
        expect([
          for (final e in await db.select(db.entries).get())
            '${e.kind.name} ${e.amount} ${e.note}',
        ], expected);
      });

  const both = ['expense 25000 Ravi', 'income 6000000 Salary'];
  rows(
    'a dash in empty debit cells',
    'Date,Description,Debit,Credit\n01/04/2027,Tea,250.00,-\n02/04/2027,Pay,-,500.00\n03/04/2027,Rent,300.00,-\n',
    ['expense 25000 Tea', 'expense 30000 Rent'],
  );
  rows(
    'one reversal in the debit column',
    'Date,Description,Debit,Credit\n01/04/2027,Tea,250.00,\n02/04/2027,Back,-50.00,\n03/04/2027,Rent,300.00,\n',
    ['expense 25000 Tea', 'income 5000 Back', 'expense 30000 Rent'],
  );
  rows(
    'names repeated on page 2',
    'Date,Description,Amount,Dr / Cr\n01/04/2027,Ravi,250.00,DR\nDate,Description,Amount,Dr / Cr\n02/04/2027,Salary,60000.00,CR\n',
    both,
  );
  rows(
    'a footer in the DR/CR column',
    'Date,Description,Amount,Type\n01/04/2027,Ravi,250.00,DR\n02/04/2027,Salary,60000.00,CR\nTotal debits,1,250.00,-\n',
    both,
  );
  rows(
    'D and C',
    'Date,Description,Amount,D/C\n01/04/2027,Ravi,250.00,D\n02/04/2027,Salary,60000.00,C\n',
    both,
  );
  rows(
    'Withdrawal and Deposit',
    'Date,Description,Amount,Transaction Type\n01/04/2027,Ravi,250.00,Withdrawal\n02/04/2027,Salary,60000.00,Deposit\n',
    both,
  );
  rows(
    'only CR is marked',
    'Date,Transaction Details,Amount(in Rs),BillingAmountSign\n01/04/2027,Swiggy,450.00,\n02/04/2027,Payment,5000.00,CR\n',
    ['expense 45000 Swiggy', 'income 500000 Payment'],
  );
  rows(
    'marks in brackets',
    'Date,Narration,Withdrawal (Dr)/Deposit (Cr)\n01/04/2027,Ravi,250.00(Dr)\n02/04/2027,Salary,"60,000.00(Cr)"\n',
    both,
  );
  rows(
    'a balance line above the table',
    'Balance as on,01/04/2027,"10,000.00"\nDate,Narration,Ref,Debit,Credit,Balance\n01/04/2027,Ravi,12,250.00,,9750.00\n',
    ['expense 25000 Ravi'],
  );
  rows(
    'an address with commas above the table',
    'MR RAJ,FLAT NO B,GREEN PARK,MG ROAD,BENGALURU,KARNATAKA\nDate,Narration,Ref,Debit,Credit,Balance\n01/04/2027,Ravi,A12,250.00,,9750.00\n',
    ['expense 25000 Ravi'],
  );
  rows(
    'Transaction Remarks',
    'Date,Transaction Remarks,Withdrawal Amount (INR )\n01/04/2027,Ravi,250.00\n',
    ['expense 25000 Ravi'],
  );
  rows(
    'PARTICULARS, DR and CR',
    'Tran Date,PARTICULARS,DR,CR,BAL\n01-04-2027,Ravi,250.00,,9750.00\n',
    ['expense 25000 Ravi'],
  );
  rows(
    'a line break after a space in the date',
    'Date,Narration,Debit\n"01/04/2027 \n10:11:12",Ravi,250\n',
    ['expense 25000 Ravi'],
  );
  rows(
    'cells written as formulas',
    'Date,Narration,Debit\n="01/04/2027",Ravi,="250.00"\n',
    ['expense 25000 Ravi'],
  );

  testWidgets('the amount column can be chosen by hand', (tester) async {
    await pick(
      tester,
      'Balance as on,01/04/2027,"10,000.00"\nWhen,What,Ref,Out,In,Rest\n01/04/2027,Ravi,12,250.00,,9750.00\n',
    );
    await reachAndTap(tester, find.text('Amount'));
    expect(find.textContaining('Column 3'), findsWidgets);
    expect(find.textContaining('Column 4'), findsWidgets);
  });

  testWidgets('the same bank file twice is all duplicates', (tester) async {
    final csv =
        'Date,Narration,Debit,Credit\n01/04/27,"UPI ${'x' * 198} y",250,\n01/04/27,Tea,20,\n01/04/27,Tea,20,\n02/04/27,"A\nB","1,25,000.50",\n';
    final db = await pick(tester, csv);
    await tester.tap(button.last);
    await tester.pumpAndSettle();
    expect((await db.select(db.entries).get()).length, 4);
    await reachAndTap(tester, find.text('Import a CSV file'));
    await reachAndTap(tester, find.text('Choose a file'));
    expect(
      find.bySemanticsLabel('0 to import, 4 already here, 0 unreadable'),
      findsOneWidget,
    );
  });
}
