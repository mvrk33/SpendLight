import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/look.dart';
import 'package:spendlight/domain/quick_entry.dart';

final calendar = MonthCalendar(const StartDay(1));
final today = Day(2027, 4, 12);

QuickEntry entry({
  String id = 'a',
  int amount = 2000,
  String? categoryId = 'builtin-eatingOut',
}) => QuickEntry(
  id: id,
  amount: amount,
  note: 'Chai',
  categoryId: categoryId,
  day: today,
  at: 5000,
);

void main() {
  late AppDatabase db;
  late LedgerStore store;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = LedgerStore(db);
  });
  tearDown(() => db.close());

  Future<int> spent() async => (await store.month(
    calendar.containing(today),
    calendar,
  )).summary(today).spent;

  test('one from the home screen is saved once, whatever happens', () async {
    expect(await store.addOnce(entry(), calendar: calendar), isTrue);
    expect(await store.addOnce(entry(), calendar: calendar), isFalse);
    expect(await spent(), 2000);
    final saved = (await store.entry('a'))!;
    expect((saved.note, saved.day), ('Chai', today));
    expect(saved.categoryId, 'builtin-eatingOut');
    // When it was added there, and not when the app took it.
    expect(saved.createdAt, 5000);
    // Also when it was deleted since.
    await store.deleteEntry('a');
    expect(await store.addOnce(entry(), calendar: calendar), isFalse);
    expect(await spent(), 0);
  });

  test('one whose category is gone is saved without it', () async {
    await store.addOnce(entry(categoryId: 'nowhere'), calendar: calendar);
    await store.addOnce(entry(id: 'b', categoryId: null), calendar: calendar);
    expect((await store.entry('a'))!.categoryId, isNull);
    expect(await spent(), 4000);
  });

  test('both ways to write it down come back', () {
    Object? again(Object? json) => jsonDecode(jsonEncode(json));
    final read = QuickEntry.fromJson(again(entry().toJson()))!;
    expect(read.toJson(), entry().toJson());
    for (final change in [
      {'amount': 0},
      {'amount': -5},
      {'amount': 1.5},
      {'day': 'soon'},
      {'id': ''},
      {'at': null},
    ]) {
      expect(
        QuickEntry.fromJson({...entry().toJson(), ...change}),
        isNull,
        reason: '$change',
      );
    }
    const settings = QuickSettings(
      currency: 'INR',
      region: 'en-IN',
      language: 'hi',
      look: Look(mode: LookMode.dark, accent: Tint(205, 85)),
      builtIns: ['fun'],
      withoutPin: true,
    );
    expect(
      QuickSettings.fromJson(again(settings.toJson()))!.toJson(),
      settings.toJson(),
    );
    expect(QuickSettings.fromJson({'currency': 'INR'}), isNull);
  });
}
