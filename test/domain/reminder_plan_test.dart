import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/copy_plan.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/reminder_plan.dart';

final calendar = MonthCalendar(const StartDay(1));
final january = calendar.containing(Day(2027, 1, 1));
final february = calendar.after(january);
final march = calendar.after(february);
final end = march.end;

ReminderBill bill(
  String name,
  Day? due, {
  BillReminder reminder = BillReminder.toPay,
  bool isOpen = true,
}) => ReminderBill(
  seriesId: name,
  name: name,
  planned: 100,
  dueDate: due,
  reminder: reminder,
  isOpen: isOpen,
);

CopySource source(String name, int? day, {Day? lastDay, String? id}) =>
    CopySource(
      seriesId: id ?? name,
      name: name,
      planned: 100,
      categoryId: 'home',
      dueDay: day,
      lastDay: lastDay,
    );

ReminderMonth month(
  Period period, {
  bool isSetUp = false,
  List<ReminderBill> bills = const [],
  List<CopySource> sources = const [],
}) => ReminderMonth(
  period: period,
  isSetUp: isSetUp,
  bills: bills,
  sources: sources,
);

void main() {
  List<PlannedReminder> plan(
    List<ReminderBill> bills, {
    ReminderSettings settings = const ReminderSettings(isOn: true),
    List<Period> toSetUp = const [],
    Day? today,
  }) => planReminders(
    bills: bills,
    toSetUp: toSetUp,
    settings: settings,
    today: today ?? Day(2027, 1, 1),
    end: end,
  );
  List<String> days(List<PlannedReminder> reminders) => [
    for (final r in reminders)
      if (!r.isLast) '${r.day}'.substring(5),
  ];

  group('when to remind', () {
    test('the day before, once for all bills of a day', () {
      final reminders = plan([
        bill('Rent', Day(2027, 1, 5)),
        bill('Power', Day(2027, 1, 5)),
        bill('Water', Day(2027, 1, 9)),
      ]);
      expect(days(reminders), ['01-04', '01-08']);
      expect(reminders.first.bills.map((b) => b.name), ['Power', 'Rent']);
      expect(reminders.first.until, Day(2027, 1, 5));
      expect(reminders.first.id, 20270104);
    });

    test('nothing when off, paid, skipped, unwanted or without a day', () {
      expect(
        plan([
          bill('Rent', Day(2027, 1, 5)),
        ], settings: const ReminderSettings()),
        isEmpty,
      );
      expect(
        plan([
          bill('Paid', Day(2027, 1, 5), isOpen: false),
          bill('Off', Day(2027, 1, 5), reminder: BillReminder.off),
          bill('No day', null),
          bill('Overdue', Day(2026, 12, 30)),
        ]),
        isEmpty,
      );
    });

    test('an automatic payment is never announced on the day itself', () {
      final bills = [
        bill('EMI', Day(2027, 1, 5), reminder: BillReminder.automatic),
      ];
      ReminderSettings on(Set<int> before) =>
          ReminderSettings(isOn: true, daysBefore: before);
      expect(days(plan(bills, settings: on({0, 3}))), ['01-02']);
      expect(days(plan(bills, settings: on({0}))), ['01-04']);
    });

    test('one from this week stays until its bill is due', () {
      const settings = ReminderSettings(isOn: true, daysBefore: {3});
      final bills = [bill('Rent', Day(2027, 1, 5))];
      expect(days(plan(bills, settings: settings, today: Day(2027, 1, 5))), [
        '01-02',
      ]);
      expect(plan(bills, settings: settings, today: Day(2027, 1, 6)), isEmpty);
    });

    test('never more than iOS keeps, and the end is announced', () {
      final reminders = plan([
        for (var i = 1; i < 90; i++) bill('$i', Day(2027, 1, 1).addDays(i)),
      ]);
      expect(reminders, hasLength(60));
      expect(reminders.last.isLast, isTrue);
      expect(reminders.last.day > reminders[58].day, isTrue);
      expect({for (final r in reminders) r.id}, hasLength(60));
    });
  });

  group('months that are not set up', () {
    ({List<ReminderBill> bills, List<Period> toSetUp, List<CopySource> sources})
    expected(List<ReminderMonth> months, {ReminderMonth? before}) =>
        expectedBills(before: before, months: months, calendar: calendar);

    final filled = month(
      january,
      isSetUp: true,
      sources: [
        source('Rent', 31),
        source('Loan', 10, lastDay: Day(2027, 2, 20)),
        source('Gift', null),
      ],
    );

    test('their bills are foreseen from the month before', () {
      final result = expected([filled, month(february), month(march)]);
      expect(
        [for (final b in result.bills) '${b.name} ${b.dueDate}'],
        [
          'Rent 2027-02-28',
          'Loan 2027-02-10',
          'Gift null',
          'Rent 2027-03-31',
          'Gift null',
        ],
      );
      expect(result.toSetUp, [february, march]);
    });

    test('a month that is set up is taken as it is, also when empty', () {
      final result = expected([
        filled,
        month(february, isSetUp: true),
        month(march),
      ]);
      expect(result.bills, isEmpty);
      expect(result.toSetUp, isEmpty);
    });

    test('one bill added early does not silence the others', () {
      final result = expected([
        filled,
        month(
          february,
          bills: [bill('Party', Day(2027, 2, 14))],
          sources: [source('Party', 14)],
        ),
      ]);
      expect(result.bills.map((b) => b.name), ['Rent', 'Loan', 'Gift']);
      expect(result.toSetUp, isEmpty);
    });

    test('a bill typed again by hand is not counted twice', () {
      final result = expected([
        month(
          january,
          isSetUp: true,
          sources: [
            source('EMI', 5, id: 'a'),
            source('EMI', 20, id: 'b'),
          ],
        ),
        month(february, bills: [bill(' emi', Day(2027, 2, 5))]),
      ]);
      expect(result.bills.single.dueDate, Day(2027, 2, 20));
    });
  });

  test('the reminder to set up a month stops after a week', () {
    expect(days(plan([], toSetUp: [february])), ['02-01']);
    expect(days(plan([], toSetUp: [february], today: Day(2027, 2, 7))), [
      '02-01',
    ]);
    expect(plan([], toSetUp: [february], today: Day(2027, 2, 8)), isEmpty);
    const settings = ReminderSettings(isOn: true, newMonth: false);
    expect(plan([], toSetUp: [february], settings: settings), isEmpty);
  });

  test('settings survive being stored, and nonsense becomes the default', () {
    const settings = ReminderSettings(
      isOn: true,
      daysBefore: {0, 7},
      minuteOfDay: 1200,
      newMonth: false,
      detail: ReminderDetail.names,
    );
    expect(
      ReminderSettings.fromStored(settings.toStored()).toStored(),
      settings.toStored(),
    );
    final odd = ReminderSettings.fromStored({
      'on': 'yes',
      'before': [99, 'x'],
      'at': -5,
      'show': 7,
    });
    expect(odd.toStored(), const ReminderSettings().toStored());
    expect(ReminderSettings.fromStored('x').isOn, isFalse);
  });

  test('a list that was cut off ends with the notice, not weeks later', () {
    final reminders = plan([
      for (var i = 1; i < 90; i++) bill('$i', Day(2027, 1, 1).addDays(i)),
    ]);
    expect(reminders.last.day, reminders[58].day.addDays(1));
    expect(plan([bill('Rent', Day(2027, 1, 5))]).last.day, end);
  });

  test('a bill far ahead does not put the notice off', () {
    final reminders = plan([
      bill('Rent', Day(2027, 3, 20)),
      bill('Insurance', Day(2027, 8, 10)),
      bill('On the same day', end.addDays(1)),
    ]);
    expect(
      [for (final r in reminders) '${r.day}${r.isLast ? ' notice' : ''}'],
      ['2027-03-19', '$end', '${end.addDays(1)} notice', '2027-08-09'],
    );
  });
}
