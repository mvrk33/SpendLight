import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/backup/backup_store.dart';
import 'package:spendlight/data/files/csv_store.dart';
import 'package:spendlight/data/stores/activity_store.dart';
import 'package:spendlight/data/stores/category_store.dart';
import 'package:spendlight/data/stores/history_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/bill_habits.dart';
import 'package:spendlight/domain/bill_rhythm.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/copy_plan.dart';
import 'package:spendlight/domain/csv_codec.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/reminder_plan.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(Day(2027, 4, 1));
final may = calendar.after(april);
final june = calendar.after(may);
final july = calendar.after(june);

BillRhythm weekly(Day first, {int every = 1}) =>
    BillRhythm(BillRepeat.week, every, first);
BillRhythm months(int every, Day first) =>
    BillRhythm(BillRepeat.month, every, first, dueDay: first.day);

void main() {
  late AppDatabase db;
  late LedgerStore store;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = LedgerStore(db);
  });
  tearDown(() => db.close());

  Future<MonthData> month(Period period, [MonthCalendar? other]) =>
      store.month(period, other ?? calendar);

  Future<String> bill(
    String name,
    int amount, {
    BillRhythm? rhythm,
    int? dueDay,
    Period? period,
    Day? lastDay,
  }) => store.addFixed(
    period: period ?? april,
    calendar: calendar,
    name: name,
    planned: amount,
    categoryId: 'builtin-home',
    dueDay: dueDay,
    rhythm: rhythm,
    lastDay: lastDay,
  );

  Future<CopyPlan> planFor(Period to, {Period? from, MonthCalendar? by}) async {
    final data = await month(to, by);
    return CopyPlan.of(
      from: await store.copySources(from ?? data.copySources.first),
      to: data.period,
      calendar: by ?? calendar,
      existing: {for (final i in data.fixed) i.seriesId},
    );
  }

  Future<MonthStart> start(Period to, {Period? from}) async => store.startMonth(
    period: to,
    copy: [
      for (final row in (await planFor(to, from: from)).ready)
        (row: row, planned: row.source.planned),
    ],
  );

  Future<List<String>> dates(Period period, [String? name]) async => [
    for (final item in (await month(period)).fixed)
      if (name == null || item.name == name) '${item.dueDate}'.substring(5),
  ];

  Future<void> edit(
    FixedItemRow item, {
    Day? today,
    String? name,
    int? planned,
    BillRhythm? rhythm,
    int? dueDay,
    Day? lastDay,
    FixedStatus? status,
  }) => store.updateFixed(
    item,
    calendar: calendar,
    today: today ?? april.start,
    name: name ?? item.name,
    planned: planned ?? item.planned,
    categoryId: item.categoryId,
    dueDay: dueDay,
    rhythm: rhythm,
    lastDay: lastDay,
    status: status,
  );

  group('setting up months', () {
    test('a quarterly bill comes back when it is due', () async {
      await bill('Rent', 8000, dueDay: 5);
      await bill('Fees', 9000, rhythm: months(3, Day(2027, 4, 10)));
      await start(may);
      expect(await dates(may), ['05-05']);
      final inMay = await planFor(june);
      expect([for (final row in inMay.ended) row], isEmpty);
      await start(june);
      expect((await start(july)).added, 2);
      expect(await dates(july), ['07-05', '07-10']);
      expect(await dates(july, 'Fees'), ['07-10']);
    });

    test('copying twice adds nothing, and Undo takes back all', () async {
      await bill('Maid', 500, rhythm: weekly(Day(2027, 4, 2)));
      await bill('Fees', 9000, rhythm: months(1, Day(2027, 5, 10)));
      final started = await start(may);
      expect(started.added, 2);
      expect((await month(may)).fixed, hasLength(5));
      expect((await start(may)).added, 0);
      await store.undoStart(started);
      expect((await month(may)).fixed, isEmpty);
      expect((await start(may)).added, 2);
    });

    test(
      'a bill that is first due later is kept, and counts nowhere',
      () async {
        final id = await bill(
          'Insurance',
          120000,
          rhythm: months(12, Day(2027, 7, 20)),
        );
        final data = await month(april);
        expect(data.fixed, isEmpty);
        expect(data.isEmpty, isTrue);
        expect(data.summary(Day(2027, 4, 2)).fixed, 0);
        expect((await store.fixedItem(id))!.status, FixedStatus.skipped);
        // Nothing is due in May, so nobody is asked to set it up.
        expect((await month(may)).needsSetup, isFalse);
        expect((await month(july)).needsSetup, isTrue);
        expect((await start(july)).added, 1);
        expect(await dates(july), ['07-20']);
      },
    );

    test(
      'a month that only keeps such a bill is not the one to copy',
      () async {
        await bill('Rent', 8000, dueDay: 5);
        await store.startMonth(period: may, copy: const []);
        await bill(
          'Insurance',
          1,
          rhythm: months(12, Day(2027, 7, 20)),
          period: may,
        );
        expect((await month(june)).copySources, [april]);
        expect((await start(july)).added, 2);
      },
    );

    test('the latest name and amount are taken, whatever is copied', () async {
      await bill('Rent', 8000, dueDay: 5);
      await bill('Fees', 9000, rhythm: months(3, Day(2027, 4, 10)));
      await start(may);
      await start(june);
      await start(july);
      final fees = (await month(july)).fixed
          .firstWhere((i) => i.name == 'Fees');
      await edit(fees, name: 'School fees', planned: 9900);
      final october = calendar.step(july, 3);
      final row = (await planFor(october, from: april)).ready.last;
      expect((row.source.name, row.source.planned), ('School fees', 9900));
      expect(row.dueDates, [Day(2027, 10, 10)]);
    });

    test('months that were skipped do not end or shift it', () async {
      await bill('Fees', 9000, rhythm: months(3, Day(2027, 4, 10)));
      await bill('Maid', 500, rhythm: weekly(Day(2027, 4, 2), every: 2));
      final january = calendar.step(april, 9);
      await start(january);
      expect(await dates(january), ['01-07', '01-10', '01-21']);
    });

    test('a bill with an end is said to have ended once', () async {
      await bill(
        'Course',
        900,
        rhythm: weekly(Day(2027, 4, 2)),
        lastDay: Day(2027, 4, 20),
      );
      await bill('Rent', 8000, dueDay: 5);
      expect(await dates(april, 'Course'), ['04-02', '04-09', '04-16']);
      final toMay = await planFor(may);
      expect(toMay.ended.single.source.name, 'Course');
      expect(toMay.freed, 0);
      await start(may);
      expect((await planFor(june)).ended, isEmpty);
    });

    test('what is typed for a later month is kept with the month', () async {
      await bill('Rent', 8000, dueDay: 5);
      final started = await store.startMonth(
        period: may,
        copy: const [],
        newBills: [
          NewBill(
            may,
            calendar: calendar,
            name: 'Insurance',
            categoryId: 'builtin-home',
            planned: 5,
            rhythm: months(12, Day(2027, 7, 1)),
            isTyped: true,
          ),
        ],
      );
      expect((await store.watchBillsWithRhythm().first), hasLength(1));
      await store.undoStart(started);
      expect((await store.watchBillsWithRhythm().first), isEmpty);
    });
  });

  group('taking back', () {
    Future<CopySource> source() async => (await store.billsWithRhythm()).single;

    test('a deleted payment leaves nothing behind', () async {
      final id = await bill('Fees', 9000, rhythm: months(3, Day(2027, 4, 10)));
      await store.markPaid(id, actual: 9500);
      await store.deleteFixed(id);
      expect((await source()).actual, isNull);
      await store.restoreFixed(id);
      expect((await source()).actual, 9500);
    });

    test('a month never loses a bill that was deleted before it', () async {
      final id = await bill('Maid', 500, rhythm: weekly(Day(2027, 4, 30)));
      final started = await start(may);
      await store.deleteFixed(id);
      await store.undoStart(started);
      expect((await month(may)).fixed, isEmpty);
      expect((await source()).name, 'Maid');
    });
  });

  group('changing how often', () {
    test('leaves what is paid, and what was due before', () async {
      await bill('Maid', 500, rhythm: weekly(Day(2027, 4, 2)));
      final all = (await month(april)).fixed;
      await store.markPaid(all[0].id, actual: 550);
      await edit(all[2], rhythm: weekly(Day(2027, 4, 16), every: 2));
      expect(await dates(april), ['04-02', '04-09', '04-16', '04-30']);
      final now = (await month(april)).fixed;
      expect((now[0].actual, now[0].status), (550, FixedStatus.paid));
      expect(now[1].status, FixedStatus.open);
      await start(may);
      expect(await dates(may), ['05-14', '05-28']);
    });

    test('a paid monthly bill becomes quarterly from its next time', () async {
      final id = await bill('Water', 700, dueDay: 5);
      await store.markPaid(id);
      final item = (await store.fixedItem(id))!;
      await edit(item, dueDay: 5, rhythm: months(3, Day(2027, 7, 5)));
      expect(await dates(april), ['04-05']);
      expect((await planFor(may)).ready, isEmpty);
      expect((await planFor(july)).ready.single.dueDates, [Day(2027, 7, 5)]);
    });

    test('the next payment can move out of the month', () async {
      final id = await bill('Water', 700, dueDay: 5);
      await edit(
        (await store.fixedItem(id))!,
        name: 'Water tax',
        planned: 800,
        rhythm: months(6, Day(2027, 6, 5)),
      );
      expect((await month(april)).fixed, isEmpty);
      final row = (await planFor(june)).ready.single;
      expect((row.source.name, row.source.planned), ('Water tax', 800));
    });

    test('a weekly bill can become monthly, with its new amount', () async {
      await bill('Maid', 500, rhythm: weekly(Day(2027, 4, 2)));
      final all = (await month(april)).fixed;
      await store.markPaid(all[0].id);
      await edit(all[1], planned: 2000, rhythm: const BillRhythm.monthly(20));
      expect(await dates(april), ['04-02', '04-20']);
      final row = (await planFor(may)).ready.single;
      expect(row.source.planned, 2000);
      expect(row.dueDates, [Day(2027, 5, 20)]);
    });

    test('also when nothing is left to pay in this month', () async {
      await bill('Maid', 500, rhythm: weekly(Day(2027, 4, 2)));
      final all = (await month(april)).fixed;
      await store.markPaid(all[0].id);
      await edit(all[1], planned: 2000, rhythm: const BillRhythm.monthly(1));
      expect(await dates(april), ['04-02']);
      final row = (await planFor(may)).ready.single;
      expect(row.source.planned, 2000);
      expect(row.dueDates, [Day(2027, 5, 1)]);
      expect(row.source.isMonthly, isTrue);
    });

    test('reaches later months that are set up, but nothing paid', () async {
      await bill('Rent', 8000, dueDay: 5);
      await bill('Maid', 500, rhythm: weekly(Day(2027, 4, 2)));
      await start(may);
      final first = (await month(may)).fixed
          .firstWhere((i) => i.name == 'Maid');
      await store.markPaid(first.id);
      final last = (await month(april)).fixed.last;
      await edit(last, rhythm: weekly(Day(2027, 4, 30), every: 2));
      expect(await dates(may, 'Maid'), ['05-07', '05-14', '05-28']);
      expect(await dates(may, 'Rent'), ['05-05']);
    });

    test('a new amount goes to the payments after it', () async {
      await bill('Maid', 500, rhythm: weekly(Day(2027, 4, 2)));
      final all = (await month(april)).fixed;
      await store.markPaid(all[4].id);
      await edit(all[2], planned: 600);
      expect(
        [for (final item in (await month(april)).fixed) item.planned],
        [500, 500, 600, 600, 500],
      );
    });

    test('of a bill that is not due now', () async {
      await bill('Rent', 8000, dueDay: 5);
      await bill('Fees', 9000, rhythm: months(3, Day(2027, 4, 10)));
      await start(may);
      final fees = (await store.watchBillsWithRhythm().first).single;
      Future<void> change(BillRhythm rhythm, Day? lastDay) =>
          store.updateBillWithRhythm(
            fees.seriesId,
            period: may,
            calendar: calendar,
            today: april.start,
            name: 'School',
            planned: 9500,
            categoryId: 'builtin-family',
            rhythm: rhythm,
            lastDay: lastDay,
            reminder: BillReminder.automatic,
          );
      await change(fees.rhythm, null);
      expect(await dates(may), ['05-05']);
      expect((await month(april)).fixed.last.name, 'Fees');
      final now = (await store.billWithRhythm(fees.seriesId))!;
      expect(
        (now.name, now.planned, now.reminder),
        ('School', 9500, BillReminder.automatic),
      );
      // Due in a month that is set up already, it has to be there.
      await change(months(2, Day(2027, 5, 20)), null);
      expect(await dates(may, 'School'), ['05-20']);
      expect(await dates(april, 'Fees'), ['04-10']);
      await change(months(2, Day(2027, 5, 20)), Day(2027, 5, 1));
      expect(await dates(may, 'School'), isEmpty);
    });

    test('an ordinary bill keeps its rules', () async {
      final id = await bill('Rent', 8000, dueDay: 5);
      await start(may);
      await edit((await store.fixedItem(id))!, dueDay: 9);
      expect(await dates(april), ['04-09']);
      expect(await dates(may), ['05-05']);
    });
  });

  group('ending', () {
    test('keeps what is paid, and Undo brings the rest back', () async {
      await bill('Maid', 500, rhythm: weekly(Day(2027, 4, 2)));
      final all = (await month(april)).fixed;
      await store.markPaid(all[0].id);
      await start(may);
      final end = await store.endBill(all[2].seriesId, from: all[2].dueDate!);
      expect(await dates(april), ['04-02', '04-09']);
      expect((await month(may)).fixed, isEmpty);
      expect((await planFor(june, from: may)).ready, isEmpty);
      await store.undoEndBill(end);
      expect(await dates(april), hasLength(5));
      expect(await dates(may), hasLength(4));
      expect((await store.seriesOf(all[0])).lastDay, isNull);
    });

    test('a payment that was made is never after the end', () async {
      await bill('Maid', 500, rhythm: weekly(Day(2027, 4, 2)));
      final all = (await month(april)).fixed;
      await store.markPaid(all[3].id);
      await store.endBill(all[1].seriesId, from: all[1].dueDate!);
      expect(await dates(april), ['04-02', '04-23']);
      expect((await store.seriesOf(all[0])).lastDay, Day(2027, 4, 23));
    });

    test('deleting one payment does not end it', () async {
      final id = await bill(
        'Insurance',
        5000,
        rhythm: months(12, Day(2027, 4, 10)),
      );
      await store.deleteFixed(id);
      expect((await month(april)).fixed, isEmpty);
      final next = calendar.step(april, 12);
      expect((await planFor(next)).ready.single.source.planned, 5000);
      await store.restoreFixed(id);
      expect(await dates(april), ['04-10']);
      // Nor does making it an ordinary expense.
      await store.markPaid(id);
      await store.moveFixedToSpending(
        (await store.fixedItem(id))!,
        Day(2027, 4, 10),
      );
      expect((await planFor(next)).ready, hasLength(1));
      expect((await month(april)).entries.single.amount, 5000);
    });
  });

  group('another start day', () {
    final today = Day(2027, 4, 6);

    /// Months from the 25th, in February.
    final now = Day(2027, 2, 12);
    final by25 = MonthCalendar(const StartDay(25));
    Future<MonthData> longer(int day, MonthCalendar from) async {
      final changed = await store.changeStartDay(
        StartDay(day),
        calendar: from,
        today: now,
      );
      expect(changed, isA<StartDayAllowed>());
      final by = await SettingsStore(db).calendar();
      return store.month(by.containing(now), by);
    }

    test('a second payment that was deleted stays deleted', () async {
      final here = by25.containing(now);
      await store.setSalary(50000, period: here, onlyThisMonth: false);
      await store.addFixed(
        period: here,
        calendar: by25,
        name: 'Rent',
        planned: 8000,
        categoryId: 'builtin-home',
        dueDay: 3,
      );
      final (feb, march) = (Day(2027, 2, 3), Day(2027, 3, 3));
      final data = await longer(15, by25);
      expect([for (final item in data.fixed) item.dueDate], [feb, march]);
      expect(data.summary(now).left, 34000);
      await store.markPaid(data.fixed.last.id);
      await store.moveFixedToSpending(
        (await store.fixedItem(data.fixed.last.id))!,
        march,
      );
      final after = await longer(10, await SettingsStore(db).calendar());
      expect([for (final item in after.fixed) item.dueDate], [feb]);
      expect(after.summary(now).left, 34000);
    });

    test('a bill that came weekly gets its day in the longer month', () async {
      final id = await store.addFixed(
        period: by25.containing(now),
        calendar: by25,
        name: 'Maid',
        planned: 500,
        categoryId: 'builtin-home',
        rhythm: weekly(Day(2027, 1, 25)),
      );
      final all = (await month(by25.containing(now), by25)).fixed;
      for (final item in all) {
        await store.markPaid(item.id);
      }
      await store.updateFixed(
        (await store.fixedItem(id))!,
        calendar: by25,
        today: now,
        name: 'Maid',
        planned: 500,
        categoryId: 'builtin-home',
        dueDay: 25,
        rhythm: const BillRhythm.monthly(25),
        lastDay: null,
      );
      final data = await longer(1, by25);
      expect(data.fixed.last.dueDate, Day(2027, 2, 25));
      expect(data.fixed.last.status, FixedStatus.open);
    });

    test('adds what falls into the longer month, and takes it back', () async {
      await bill('Rent', 8000, dueDay: 5);
      await bill('Maid', 500, rhythm: weekly(Day(2027, 4, 2), every: 4));
      await bill('Fees', 9000, rhythm: months(3, Day(2027, 5, 10)));
      await bill('Later', 1, rhythm: months(3, Day(2027, 5, 26)));
      final plan = await store.changeStartDay(
        const StartDay(25),
        calendar: calendar,
        today: today,
      );
      final extra = (plan as StartDayAllowed).extra;
      expect(
        {for (final payment in extra) '${payment.name} ${payment.date}'},
        // 30 April was there already.
        {'Rent 2027-05-05', 'Fees 2027-05-10'},
      );
      final changed = await SettingsStore(db).calendar();
      final data = await month(changed.containing(today), changed);
      expect(data.fixed, hasLength(5));

      await store.changeStartDay(
        const StartDay(1),
        calendar: changed,
        today: today,
      );
      expect(await dates(april), ['04-02', '04-05', '04-30']);
      final toMay = await planFor(may);
      expect(
        {for (final row in toMay.ready) row.source.name},
        {'Rent', 'Maid', 'Fees', 'Later'},
      );
    });
  });

  test('a longer month never has the 30th twice', () async {
    // Months that start on their last day: 30 February is the 28th, because
    // the 29th belongs to March already.
    final last = MonthCalendar(StartDay.last);
    final today = Day(2028, 2, 3);
    final february = last.containing(today);
    await store.addFixed(
      period: february,
      calendar: last,
      name: 'Water',
      planned: 700,
      categoryId: 'builtin-home',
      rhythm: months(2, Day(2027, 12, 30)),
    );
    final plan = await store.changeStartDay(
      const StartDay(10),
      calendar: last,
      today: today,
    );
    expect((plan as StartDayAllowed).month.end, Day(2028, 3, 10));
    expect(await dates(february), ['02-28']);
  });

  test(
    'counted from its next day it skips no month and doubles none',
    () async {
      final last = MonthCalendar(StartDay.last);
      final inApril = last.containing(Day(2027, 4, 10));
      Future<List<FixedItemRow>> here() async =>
          (await month(inApril, last)).fixed;
      await store.addFixed(
        period: inApril,
        calendar: last,
        name: 'Maid',
        planned: 500,
        categoryId: 'builtin-home',
        rhythm: weekly(Day(2027, 4, 2)),
      );
      for (final item in await here()) {
        await store.markPaid(item.id);
      }
      await store.updateFixed(
        (await here()).first,
        calendar: last,
        today: april.start,
        name: 'Maid',
        planned: 2000,
        categoryId: 'builtin-home',
        dueDay: 30,
        rhythm: const BillRhythm.monthly(30),
        lastDay: null,
      );
      // 30 April is the first day of May here, and was April's payment.
      final row = (await planFor(last.after(inApril), by: last)).ready.single;
      expect(
        (row.source.planned, row.dueDates.single),
        (2000, Day(2027, 5, 30)),
      );
    },
  );

  group('nothing is lost', () {
    final maidFrom = Day(2027, 4, 2);
    Future<List<FixedItemRow>> weeklyMaid() async {
      await bill('Maid', 500, rhythm: weekly(maidFrom));
      return (await month(april)).fixed;
    }

    test('the new amount, while an earlier payment is still owed', () async {
      final all = await weeklyMaid();
      await edit(all[1], planned: 2000, rhythm: const BillRhythm.monthly(1));
      expect(await dates(april), ['04-02']);
      final row = (await planFor(may)).ready.single;
      expect(
        (row.source.planned, row.dueDates.single),
        (2000, Day(2027, 5, 1)),
      );
    });

    test('nor when it was paid until the end of the next month', () async {
      final all = await weeklyMaid();
      await start(may);
      for (final item in [...all, ...(await month(may)).fixed]) {
        await store.markPaid(item.id);
      }
      await edit(all[1], planned: 2000, rhythm: const BillRhythm.monthly(5));
      final row = (await planFor(june)).ready.single;
      expect(
        (row.source.planned, row.dueDates.single),
        (2000, Day(2027, 6, 5)),
      );
      expect(await dates(may), hasLength(4));
    });

    test('a new rhythm takes its new amount to later months', () async {
      final all = await weeklyMaid();
      await start(may);
      await edit(all[0], planned: 2000, rhythm: const BillRhythm.monthly(20));
      final inMay = (await month(may)).fixed.single;
      expect((inMay.planned, inMay.dueDate), (2000, Day(2027, 5, 20)));
    });

    test('the new amount, when the last payment was settled before', () async {
      final all = await weeklyMaid();
      await store.markSkipped(all[4].id);
      await edit(all[2], planned: 600);
      final row = (await planFor(may)).ready.single;
      expect(row.source.planned, 600);
      // What is changed after that still counts.
      await edit((await store.fixedItem(all[3].id))!, planned: 650);
      expect((await planFor(may)).ready.single.source.planned, 650);
      expect((await month(april)).fixed, hasLength(5));
    });

    test('nor is one paid twice that was made on the new day', () async {
      final all = await weeklyMaid();
      await store.markPaid(all[3].id);
      await edit(all[1], planned: 2000, rhythm: const BillRhythm.monthly(23));
      expect(await dates(april), ['04-02', '04-23']);
      final row = (await planFor(may)).ready.single;
      expect(
        (row.source.planned, row.dueDates.single),
        (2000, Day(2027, 5, 23)),
      );
    });

    test('an amount that only a later month has stays there', () async {
      final all = await weeklyMaid();
      await start(may);
      await edit((await month(may)).fixed.first, planned: 600);
      await edit(all[0], rhythm: weekly(maidFrom, every: 2));
      expect(
        [for (final item in (await month(may)).fixed) item.planned],
        [600, 600],
      );
    });

    test('a later month from which it was left out stays without it', () async {
      final all = await weeklyMaid();
      await store.startMonth(period: may, copy: const []);
      await edit(all[0], rhythm: weekly(maidFrom, every: 2));
      expect((await month(may)).fixed, isEmpty);
    });

    test('changes to a bill that became monthly in between', () async {
      final id = await bill('Fees', 9000, rhythm: months(3, Day(2027, 5, 10)));
      final series = (await store.fixedItem(id))!.seriesId;
      Future<void> next(Day day) => store.updateBillWithRhythm(
        series,
        period: april,
        calendar: calendar,
        today: april.start,
        name: 'Fees',
        planned: 9000,
        categoryId: 'builtin-home',
        rhythm: months(3, day),
        lastDay: null,
        reminder: BillReminder.toPay,
      );
      await store.startMonth(period: april, copy: const []);
      await next(Day(2027, 4, 10));
      await edit(
        (await month(april)).fixed.single,
        rhythm: const BillRhythm.monthly(10),
      );
      await edit((await month(april)).fixed.single, planned: 700, dueDay: 10);
      await edit(
        (await month(april)).fixed.single,
        rhythm: months(2, Day(2027, 4, 10)),
      );
      expect((await planFor(june)).ready.single.source.planned, 700);
    });

    test('an amount that was chosen while the month was set up', () async {
      final id = await bill('Fees', 9000, rhythm: months(1, Day(2027, 5, 10)));
      final series = (await store.fixedItem(id))!.seriesId;
      await store.updateBillWithRhythm(
        series,
        period: april,
        calendar: calendar,
        today: april.start,
        name: 'Fees',
        planned: 9000,
        categoryId: 'builtin-home',
        rhythm: months(1, Day(2027, 4, 10)),
        lastDay: null,
        reminder: BillReminder.toPay,
      );
      final row = CopyPlan.of(
        from: await store.copySources(april),
        to: april,
        calendar: calendar,
        existing: const {},
      ).ready.single;
      final started = await store.startMonth(
        period: april,
        copy: [(row: row, planned: 9500)],
      );
      expect((await planFor(may)).ready.single.source.planned, 9500);
      await store.undoStart(started);
      expect((await month(april)).fixed, isEmpty);
      expect((await planFor(may)).ready.single.source.planned, 9000);
    });

    test('a change reaches the payment it is about in a later month', () async {
      final id = await bill('Fees', 9000, rhythm: months(3, Day(2027, 6, 10)));
      await store.startMonth(period: may, copy: const []);
      await start(june);
      final series = (await store.fixedItem(id))!.seriesId;
      await store.updateBillWithRhythm(
        series,
        period: may,
        calendar: calendar,
        today: april.start,
        name: 'Fees',
        planned: 9500,
        categoryId: 'builtin-home',
        rhythm: months(3, Day(2027, 6, 10)),
        lastDay: null,
        reminder: BillReminder.toPay,
      );
      expect((await month(june)).fixed.single.planned, 9500);
    });

    test('an end that is taken away brings the payments back', () async {
      final all = await weeklyMaid();
      await start(may);
      await store.deleteFixed(all[1].id);
      await store.endBill(all[0].seriesId, from: all[3].dueDate!);
      expect(await dates(april), ['04-02', '04-16']);
      await start(june);
      await edit((await store.fixedItem(all[0].id))!);
      // What was deleted by itself stays away. June was set up when it was over,
      // so nobody can have left it out there.
      expect(await dates(april), ['04-02', '04-16', '04-23', '04-30']);
      expect(await dates(may), hasLength(4));
      expect(await dates(june), hasLength(4));
    });

    test('a bill that starts again leaves the months before alone', () async {
      final all = await weeklyMaid();
      await store.markPaid(all[0].id);
      await store.endBill(all[0].seriesId, from: all[1].dueDate!);
      await bill('Rent', 8000, dueDay: 5);
      await start(may);
      await start(june);
      await store.startMonth(period: july, copy: const []);
      final today = Day(2027, 6, 12);
      await edit((await store.fixedItem(all[0].id))!, today: today);
      expect(await dates(april, 'Maid'), ['04-02']);
      expect(await dates(may, 'Maid'), isEmpty);
      // From now on, and in what is set up ahead.
      expect(await dates(june, 'Maid'), ['06-18', '06-25']);
      expect(await dates(july, 'Maid'), hasLength(5));
    });

    test('nor does it come where it was left out before', () async {
      final all = await weeklyMaid();
      await store.startMonth(period: may, copy: const []);
      await store.endBill(all[0].seriesId, from: Day(2027, 5, 10));
      await edit((await store.fixedItem(all[0].id))!);
      expect(await dates(may), isEmpty);
    });

    test('an end is told also when the bill was changed before', () async {
      final id = await bill('Course', 900, rhythm: weekly(Day(2027, 5, 1)));
      final series = (await store.fixedItem(id))!.seriesId;
      await store.startMonth(period: april, copy: const []);
      await store.updateBillWithRhythm(
        series,
        period: april,
        calendar: calendar,
        today: april.start,
        name: 'Course',
        planned: 900,
        categoryId: 'builtin-home',
        rhythm: weekly(Day(2027, 4, 9)),
        lastDay: Day(2027, 4, 20),
        reminder: BillReminder.toPay,
      );
      expect(await dates(april), ['04-09', '04-16']);
      expect((await planFor(may)).ended, hasLength(1));
    });

    test('a bill for later does not stop another start day', () async {
      await bill(
        'Insurance',
        5000,
        rhythm: months(12, Day(2027, 9, 10)),
        period: june,
      );
      final plan = await store.changeStartDay(
        const StartDay(25),
        calendar: calendar,
        today: Day(2027, 4, 6),
      );
      expect(plan, isA<StartDayAllowed>());
      final kept = await store.watchBillsWithRhythm().first;
      expect(kept.single.planned, 5000);
    });
  });

  test('reminders know the weeks and the months between', () async {
    await bill('Rent', 8000, dueDay: 5);
    await bill('Maid', 500, rhythm: weekly(Day(2027, 4, 2), every: 2));
    await bill('Fees', 9000, rhythm: months(12, Day(2027, 6, 10)));
    final input = await store.watchReminders(Day(2027, 4, 1), calendar).first;
    final planned = input.plan(
      const ReminderSettings(isOn: true, daysBefore: {0}, newMonth: false),
      Day(2027, 4, 1),
    );
    expect(
      [
        for (final reminder in planned)
          for (final bill in reminder.bills) '${bill.name} ${bill.dueDate}',
      ],
      [
        'Maid 2027-04-02', 'Rent 2027-04-05', 'Maid 2027-04-16', //
        'Maid 2027-04-30', 'Rent 2027-05-05', 'Maid 2027-05-14', //
        'Maid 2027-05-28', 'Rent 2027-06-05', 'Fees 2027-06-10', //
        'Maid 2027-06-11', 'Maid 2027-06-25', //
      ],
    );
  });

  test('payments of weekly bills are all learnt from', () async {
    await bill('Maid', 500, rhythm: weekly(Day(2027, 4, 2)));
    for (final item in (await month(april)).fixed.take(3)) {
      await store.markPaid(item.id, actual: 550);
    }
    final id = (await month(april)).fixed.first.seriesId;
    final paid = await store.billPayments(
      from: april,
      to: may,
      calendar: calendar,
    );
    expect(paid[id], hasLength(3));
    final row = (await planFor(may)).ready.single;
    expect(
      betterAmount(row, paid: paid[id]!, to: may)?.reason,
      AmountReason.sameTwice,
    );
  });

  test('the payments of a weekly bill stand together', () async {
    await bill('Maid', 500, rhythm: weekly(Day(2027, 4, 2)));
    await bill('Rent', 8000, dueDay: 5);
    final fixed = (await month(april)).fixed;
    await store.markPaid(fixed.first.id, actual: 600);
    await store.markSkipped(fixed.last.id);
    final data = await month(april);
    expect(data.fixed, hasLength(6));
    final [maid, rent] = data.bills;
    expect((maid.isSeveral, rent.isSeveral), (true, false));
    expect((maid.paid, maid.counted.length, maid.total), (1, 4, 2100));
    expect(maid.next!.dueDate, Day(2027, 4, 9));
    expect(data.summary(Day(2027, 4, 1)).fixed, 8000 + 2100);
  });

  test('a file brings the rhythm to another phone', () async {
    await bill('Rent', 8000, dueDay: 5);
    await bill('Maid', 500, rhythm: weekly(Day(2027, 4, 2)));
    await bill(
      'Insurance',
      9000,
      rhythm: months(12, Day(2027, 7, 31)),
      lastDay: Day(2030, 1, 1),
    );
    await SettingsStore(db).setCalendar(calendar);
    final file = await CsvStore(db)
        .export(currency: 'INR', categoryName: (c) => c.builtIn ?? c.name!);

    final other = AppDatabase(NativeDatabase.memory());
    addTearDown(other.close);
    final rows = readCsv(file);
    await CsvStore(other).importOwn(rows);
    // Twice, which adds nothing.
    await CsvStore(other).importOwn(rows);
    final there = LedgerStore(other);
    expect((await there.month(april, calendar)).fixed, hasLength(6));
    CopySource named(List<CopySource> bills, String name) =>
        bills.firstWhere((bill) => bill.name == name);
    for (final name in ['Maid', 'Insurance']) {
      final (here, arrived) = (
        named(await store.watchBillsWithRhythm().first, name),
        named(await there.watchBillsWithRhythm().first, name),
      );
      expect(arrived.rhythm, here.rhythm);
      expect(arrived.lastDay, here.lastDay);
      expect(arrived.planned, here.planned);
    }
  });

  test('what is only kept of a bill counts nowhere', () async {
    await bill('Insurance', 1200000, rhythm: months(12, Day(2027, 9, 10)));
    final kept = await db.select(db.fixedItems).getSingle();
    expect((kept.occurrence, kept.status), (0, FixedStatus.skipped));
    Future<int> count() async => (await BackupStore(db).read()).entries;
    expect(await count(), 0);
    expect(await ActivityStore(db).latest(9), isEmpty);
    expect(await store.oldest(calendar), isNull);
    // But its category is in use, once.
    expect(await CategoryStore(db).uses('builtin-home'), 1);
    await bill('Rent', 1500000, dueDay: 5);
    expect(await count(), 1);
    expect(await CategoryStore(db).uses('builtin-home'), 2);
    // It is no payment of a year ago either.
    await store.markPaid(
      (await month(april)).fixed.single.id,
      paidAt: DateTime(2027, 4, 5).millisecondsSinceEpoch,
    );
    final ago = await HistoryStore(db)
        .yearAgo(today: Day(2028, 2, 20), salary: 6000000);
    expect([for (final payment in ago.payments) payment.name], ['Rent']);
  });

  test('another start of the months in a file is no problem for it', () async {
    await bill('Insurance', 1200000, rhythm: months(12, Day(2027, 9, 10)));
    final other = AppDatabase(NativeDatabase.memory());
    addTearDown(other.close);
    final by25 = MonthCalendar(const StartDay(25));
    await SettingsStore(other).setCurrency('INR');
    await SettingsStore(other).setCalendar(by25);
    await LedgerStore(other).addEntry(
      amount: 5,
      day: Day(2027, 6, 2),
      calendar: by25,
      categoryId: 'builtin-fun',
    );
    final rows = readCsv(
      await CsvStore(other)
          .export(currency: 'INR', categoryName: (c) => c.name ?? c.builtIn!),
    );
    await SettingsStore(db).setCurrency('INR');
    await SettingsStore(db).setCalendar(calendar);
    await CsvStore(db).importOwn(rows);
    expect((await db.select(db.entries).get()).single.day, Day(2027, 6, 2));
    expect(await store.billsWithRhythm(), hasLength(1));
  });

  test('removed rows that are forgotten do not lose a bill', () async {
    final id = await bill(
      'Insurance',
      5000,
      rhythm: months(12, Day(2027, 4, 10)),
    );
    await store.deleteFixed(id);
    await (db.update(db.fixedItems)..where((i) => i.id.equals(id))).write(
      const FixedItemsCompanion(deletedAt: Value(1)),
    );
    await db.forgetRemoved(DateTime(2027));
    expect(await store.watchBillsWithRhythm().first, hasLength(1));
  });
}
