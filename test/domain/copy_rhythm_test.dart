import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/bill_habits.dart';
import 'package:spendlight/domain/bill_rhythm.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/copy_plan.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/reminder_plan.dart';

final calendar = MonthCalendar(const StartDay(1));
Period month(int year, int month) => calendar.containing(Day(year, month, 1));

CopySource bill(String id, BillRhythm rhythm, {Day? lastDay}) => CopySource(
  seriesId: id,
  name: id,
  planned: 1000,
  categoryId: 'c',
  dueDay: rhythm.dueDay,
  rhythm: rhythm,
  lastDay: lastDay,
);

final fees = BillRhythm(BillRepeat.month, 3, Day(2027, 4, 10));
final maid = BillRhythm(BillRepeat.week, 1, Day(2027, 4, 2));

void main() {
  CopyPlan plan(List<CopySource> from, Period to) =>
      CopyPlan.of(from: from, to: to, calendar: calendar, existing: const {});

  group('copying', () {
    test('a quarterly bill that is not due is neither ready nor ended', () {
      final source = bill('fees', fees);
      expect(
        plan([source], month(2027, 5)).rows.single.state,
        CopyState.notDue,
      );
      expect(plan([source], month(2027, 7)).ready.single.dueDates, [
        Day(2027, 7, 10),
      ]);
    });

    test('it ends after its last payment, and says nothing of a month', () {
      final source = bill('fees', fees, lastDay: Day(2027, 7, 31));
      expect(
        plan([source], month(2027, 6)).rows.single.state,
        CopyState.notDue,
      );
      final after = plan([source], month(2027, 8));
      expect(after.rows.single.state, CopyState.ended);
      expect(after.freed, 0);
      expect(source.nextFrom(Day(2027, 7, 11)), isNull);
      expect(source.nextFrom(Day(2027, 7, 10)), Day(2027, 7, 10));
    });

    test('a weekly bill gives one payment for each date', () {
      expect(
        plan([bill('maid', maid)], month(2027, 4)).ready.single.dueDates,
        hasLength(5),
      );
      expect(
        plan([bill('maid', maid)], month(2027, 5)).ready.single.dueDates,
        hasLength(4),
      );
    });

    test('bills stand by their date, wherever they come from', () {
      final rows = plan([
        bill('rent', const BillRhythm.monthly(5)),
        bill('internet', const BillRhythm.monthly(15)),
        bill('gym', const BillRhythm.monthly(null)),
        bill('fees', fees),
        bill('later', BillRhythm(BillRepeat.month, 12, Day(2028, 1, 1))),
      ], month(2027, 7)).rows;
      expect(
        [for (final row in rows) row.source.name],
        [
          'rent', 'fees', 'internet', 'gym', 'later', //
        ],
      );
    });
  });

  test('a new bill that is due later has no payment yet', () {
    NewBill typed(BillRhythm rhythm) => NewBill(
      month(2027, 5),
      calendar: calendar,
      name: 'Fees',
      categoryId: 'c',
      planned: 1,
      rhythm: rhythm,
    );
    expect(typed(fees).dueDates, isEmpty);
    expect(typed(const BillRhythm.monthly(null)).dueDates, [null]);
    expect(typed(maid).dueDates, hasLength(4));
  });

  group('another rhythm in a month that is there', () {
    SavedPayment payment(int day, {bool isOpen = true}) =>
        (id: '$day', dueDate: Day(2027, 4, day), isOpen: isOpen);
    List<Day?> on(List<int> days) => [for (final d in days) Day(2027, 4, d)];
    RhythmChange change(
      List<SavedPayment> saved,
      List<Day?> dates, {
      int? from,
      bool isMonthly = false,
      bool isSettled = false,
    }) => RhythmChange.of(
      saved,
      dates: dates,
      isMonthly: isMonthly,
      isSettled: isSettled,
      from: from == null ? null : Day(2027, 4, from),
    );
    final weekly = [
      payment(2, isOpen: false),
      payment(9),
      payment(16),
      payment(23),
      payment(30),
    ];

    test('keeps what is paid and what was due before', () {
      final result = change(weekly, on([16, 30]), from: 16);
      expect(result.moved, {'16': Day(2027, 4, 16), '23': Day(2027, 4, 30)});
      expect(result.removed, ['30']);
      expect(result.added, isEmpty);
    });

    test('never adds a second payment on a day that is paid', () {
      final result = change(
        [payment(5, isOpen: false)],
        on([5, 12, 19, 26]),
        from: 5,
        isSettled: true,
      );
      expect(result.added, on([12, 19, 26]));
      expect(result.moved, isEmpty);
    });

    test('a bill that was paid and is monthly now is done for this month', () {
      final result = change(
        [payment(5, isOpen: false)],
        on([10]),
        from: 5,
        isMonthly: true,
        isSettled: true,
      );
      expect(result.added, isEmpty);
      expect(result.moved, isEmpty);
      expect(result.removed, isEmpty);
    });

    test('a weekly bill that becomes monthly has one more payment', () {
      final result = change(weekly, on([20]), from: 9, isMonthly: true);
      expect(result.moved, {'9': Day(2027, 4, 20)});
      expect(result.removed, ['16', '23', '30']);
      // That day has passed, with what was paid on it.
      final done = change(weekly, on([1]), from: 9, isMonthly: true);
      expect(done.moved, isEmpty);
      expect(done.removed, hasLength(4));
    });

    test('that payment is not due once more when it was made already', () {
      final result = change(
        [payment(9), payment(23, isOpen: false)],
        on([23]),
        from: 9,
        isMonthly: true,
      );
      expect(result.moved, isEmpty);
      expect(result.added, isEmpty);
      expect(result.removed, ['9']);
    });

    test('a bill without a day gets one', () {
      final result = change([(id: 'x', dueDate: null, isOpen: true)], on([10]));
      expect(result.moved, {'x': Day(2027, 4, 10)});
    });
  });

  group('reminders', () {
    ReminderMonth at(
      int number, {
      bool isSetUp = false,
      List<CopySource> sources = const [],
    }) => ReminderMonth(
      period: month(2027, number),
      isSetUp: isSetUp,
      bills: const [],
      sources: sources,
    );

    test('foresee a quarterly bill two months ahead', () {
      final result = expectedBills(
        before: null,
        months: [
          at(5, isSetUp: true, sources: [bill('fees', fees)]),
          at(6),
          at(7),
        ],
        calendar: calendar,
      );
      expect(result.bills.single.dueDate, Day(2027, 7, 10));
      expect(result.toSetUp, [month(2027, 7)]);
    });

    test('foresee every date of a weekly bill once', () {
      final result = expectedBills(
        before: at(4, isSetUp: true, sources: [bill('maid', maid)]),
        months: [
          at(5, sources: [bill('maid', maid)]),
          at(6, sources: [bill('maid', maid)]),
        ],
        calendar: calendar,
      );
      final days = [for (final bill in result.bills) bill.dueDate];
      expect(days, hasLength(8));
      expect(days.toSet(), hasLength(8));
    });
  });
}
