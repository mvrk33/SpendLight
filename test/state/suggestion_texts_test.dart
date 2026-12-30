import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/activity_store.dart';
import 'package:spendlight/domain/bill_habits.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/double_check.dart';
import 'package:spendlight/domain/insight_rules.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/month_range.dart';
import 'package:spendlight/domain/month_rules.dart';
import 'package:spendlight/domain/note_memory.dart';
import 'package:spendlight/domain/spending_history.dart';
import 'package:spendlight/domain/suggestions.dart';
import 'package:spendlight/domain/usual_expenses.dart';
import 'package:spendlight/domain/what_it_leaves.dart';
import 'package:spendlight/domain/yearly_costs.dart';
import 'package:spendlight/l10n/app_localizations.dart';
import 'package:spendlight/state/entry_hints.dart';
import 'package:spendlight/state/month_hints.dart';
import 'package:spendlight/state/suggestion_texts.dart';
import 'package:spendlight/ui/dates.dart';
import 'package:spendlight/ui/money_format.dart';

import '../app/pump_app.dart' show testToday;

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);
final rupees = MoneyFormat('INR', const Locale('en', 'IN'));
final hidden = MoneyFormat('INR', const Locale('en', 'IN'), isHidden: true);

CategoryRow category(String key, {String? name}) => CategoryRow(
  createdAt: 0,
  updatedAt: 0,
  id: 'builtin-$key',
  builtIn: key,
  name: name,
  bucket: Bucket.need,
  sortOrder: 0,
);

PastExpense expense(String note, int amount, Day day, {int? minute}) =>
    PastExpense(
      id: 'e',
      monthId: '2027-04',
      day: day,
      amount: amount,
      note: note,
      categoryId: 'builtin-utilities',
      minuteOfDay: minute,
    );

void main() {
  late BuildContext context;
  late Texts texts;

  Future<void> start(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: Texts.localizationsDelegates,
        locale: dateRegions.first,
        supportedLocales: dateRegions,
        home: Builder(
          builder: (inner) {
            context = inner;
            texts = Texts.of(inner);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  testWidgets('every kind has a switch of its own', (tester) async {
    await start(tester);
    expect(
      [for (final kind in SuggestionKind.values) kindName(texts, kind)],
      [
        'Your usual expenses',
        'Categories and notes',
        'Bills counted twice',
        'Expenses added twice',
        'What an expense leaves',
        'How the month may end',
        'Expenses that come again',
        'Bill amounts',
        'Yearly costs',
        'Help with festivals',
      ],
    );
  });

  testWidgets('usual expenses', (tester) async {
    await start(tester);
    UsualChip chip(String label, int? amount) => (
      usual: UsualExpense(
        key: 'k',
        label: label,
        categoryId: 'builtin-transport',
        amount: amount,
        days: 6,
      ),
      category: category('transport'),
    );
    expect(usualLabel(texts, chip('Chai', 2000), rupees), 'Chai ₹20');
    expect(usualLabel(texts, chip('Chai', 2000), hidden), 'Chai');
    expect(usualLabel(texts, chip('Petrol', null), rupees), 'Petrol');
    expect(usualLabel(texts, chip('', 4500), rupees), 'Transport ₹45');
    expect(
      usualReason(texts, chip('Chai', 2000).usual),
      'Because you added this on 6 days in the last 60 days.',
    );
    expect(
      stopLabel(texts, UsualHint([chip('Chai', 2000)])),
      'Stop showing usual expenses',
    );
  });

  testWidgets('categories for a note', (tester) async {
    await start(tester);
    CategoryHint hint(MemoryReason reason, String about) => CategoryHint(
      RememberedCategory(
        categoryId: 'builtin-transport',
        reason: reason,
        about: about,
        times: 4,
      ),
      category('transport'),
    );
    expect(
      rememberedText(texts, hint(MemoryReason.always, 'Petrol')),
      'Petrol was Transport the last 4 times',
    );
    expect(
      rememberedText(texts, hint(MemoryReason.mostly, 'Petrol')),
      'Petrol was mostly Transport',
    );
    expect(
      rememberedText(texts, hint(MemoryReason.word, 'auto')),
      'Because of the word auto',
    );
    expect(
      stopLabel(texts, hint(MemoryReason.word, 'auto')),
      'Stop suggesting categories',
    );
    String moved(int count, Period month) => moreToMoveText(
      context,
      (
        ids: [for (var i = 0; i < count; i++) '$i'],
        note: 'Blinkit',
        from: 'a',
        to: 'b',
        month: month,
      ),
      {'a': category('shopping'), 'b': category('groceries')},
      today: testToday,
    );
    expect(
      moved(3, april),
      'Moved to Groceries. 3 more Blinkit expenses this month are in Shopping.',
    );
    expect(
      moved(1, april),
      'Moved to Groceries. 1 more Blinkit expense this month is in Shopping.',
    );
    expect(
      moved(3, calendar.before(april)),
      'Moved to Groceries. '
      '3 more Blinkit expenses in March 2027 are in Shopping.',
    );
    expect(
      moved(1, calendar.before(april)),
      'Moved to Groceries. '
      '1 more Blinkit expense in March 2027 is in Shopping.',
    );
    expect(
      (texts.moveThemToo(1), texts.moveThemToo(3)),
      ('Move it too', 'Move them too'),
    );
  });

  testWidgets('something that is there already', (tester) async {
    await start(tester);
    String said(AlreadyThere there) =>
        repeatedText(context, there, rupees, saved: '₹450 for Groceries saved');
    expect(
      // Newer versions put a narrow space before PM.
      said(AlreadyAdded(expense('', 45000, testToday, minute: 785)))
          .replaceAll('\u202F', ' '),
      '₹450 for Groceries saved. You also added this at 1:05\u00A0pm.',
    );
    expect(
      said(AlreadyAdded(expense('', 45000, testToday))),
      '₹450 for Groceries saved. The same is already there for that day.',
    );
    expect(
      said(
        const AlreadyPaid(
          FixedItem(
            id: 'i',
            name: 'Internet',
            planned: 90000,
            actual: 100000,
            status: FixedStatus.paid,
          ),
        ),
      ),
      '₹450 for Groceries saved. Internet for ₹1,000 is ticked as paid.',
    );
  });

  testWidgets('the cards on the Month screen', (tester) async {
    await start(tester);
    CardWords twice(String name) => cardWords(
      context,
      CountedTwiceCard(
        CountedTwice(
          bill: FixedItem(id: 'b', name: name, planned: 250000),
          expense: expense('', 248000, Day(2027, 4, 18)),
        ),
        category('utilities'),
      ),
      rupees,
    );
    expect(twice('Electricity'), (
      title:
          'You added ₹2,480 for Utilities on 18 Apr. '
          'Was that the Electricity bill?',
      reason: 'Because the bill of ₹2,500 is still open, so both are counted.',
      yes: 'Yes, same payment',
      done: 'Electricity: Paid. The separate expense is removed.',
    ));
    expect(twice('Phone Bill').title, endsWith('Was that the Phone Bill?'));

    CardWords gym(int dueDay, {int every = 1}) => cardWords(
      context,
      MonthlyCard(
        MonthlyExpense(
          key: 'gym',
          label: 'Gym',
          categoryId: 'builtin-health',
          amount: 120000,
          dueDay: dueDay,
          every: every,
          latest: expense('Gym', 120000, Day(2027, 4, 5)),
        ),
      ),
      rupees,
    );
    expect(gym(5, every: 3), (
      title: 'Gym, about ₹1,200 every 3 months. Make it a bill?',
      reason: 'Because you added this every 3 months, 3 times in a row.',
      yes: 'Make it a bill',
      done: 'Gym is now a bill. What is left stays the same.',
    ));
    expect(gym(5), (
      title: 'Gym, about ₹1,200 around the 5th. Make it a bill?',
      reason: 'Because you added this 3 months in a row.',
      yes: 'Make it a bill',
      done: 'Gym is now a bill. What is left stays the same.',
    ));
    for (final (day, said) in [
      (1, '1st'),
      (2, '2nd'),
      (3, '3rd'),
      (11, '11th'),
      (12, '12th'),
      (13, '13th'),
      (21, '21st'),
      (22, '22nd'),
      (23, '23rd'),
      (30, '30th'),
      (31, '31st'),
    ]) {
      expect(gym(day).title, contains(' the $said. '));
    }

    expect(
      cardWords(
        context,
        YearlyCard(
          YearlyCost(
            id: 'id',
            about: 'lic premium',
            name: 'LIC premium',
            amount: 1240000,
            paidOn: testToday,
            years: 0,
          ),
        ),
        rupees,
      ),
      (
        title:
            'LIC premium, ₹12,400. '
            'Save a little each month for the next one?',
        reason: 'Because insurance, fees and taxes often come again.',
        yes: 'Save for it',
        done: null,
      ),
    );
  });

  testWidgets('what an expense leaves', (tester) async {
    await start(tester);
    String? said({
      required int amount,
      int fromGoal = 0,
      Day? today,
      String? goal,
    }) {
      final now = today ?? testToday;
      final entry = Entry(
        id: 'e',
        kind: EntryKind.expense,
        amount: amount,
        day: now,
        fromGoal: fromGoal,
      );
      MonthInput month(List<Entry> entries) =>
          MonthInput(period: april, salary: 2000000, entries: entries);
      final leaves = WhatItLeaves.of(
        before: month(const []),
        after: month([entry]),
        expense: entry,
        today: now,
      );
      if (leaves == null) return null;
      final words = leavesText(texts, leaves, rupees, goal: goal);
      return [words.text, ?words.perDayText].join(', ');
    }

    expect(
      said(amount: 159000),
      'Leaves ₹18,410, about ₹1,022 a day from tomorrow',
    );
    expect(said(amount: 159000, today: april.lastDay), 'Leaves ₹18,410');
    expect(said(amount: 2000000), 'Leaves ₹0');
    expect(said(amount: 2120000), '₹1,200 more than is left');
    expect(
      said(amount: 159000, fromGoal: 159000, goal: 'Goa trip'),
      'Goa trip pays this. Nothing leaves this month.',
    );
  });

  testWidgets('how the month may end', (tester) async {
    await start(tester);

    /// Salary 60,000 of which [left] is left, after months that took 13,900 to
    /// 20,400 at their end. Months without spending are no example.
    MonthRange range(int left, {List<bool> logged = const [true, true, true]}) {
      InsightMonth month(Period period, int amount, Day day) => InsightMonth(
        period: period,
        summary: MonthSummary.of(
          MonthInput(
            period: period,
            salary: 6000000,
            entries: [
              if (amount > 0)
                Entry(
                  id: 'e',
                  kind: EntryKind.expense,
                  amount: amount,
                  day: day,
                ),
            ],
          ),
          today: testToday,
        ),
        isEmpty: false,
        needsSetup: false,
        hasSpending: amount > 0,
      );
      const spent = [1390000, 2040000, 1500000, 1600000];
      return MonthRange.of(
        month(april, 6000000 - left, Day(2027, 4, 3)),
        older: [
          for (final (index, isLogged) in logged.indexed)
            if (calendar.step(april, index - logged.length) case final period)
              month(period, isLogged ? spent[index] : 0, period.lastDay),
        ],
        today: testToday,
        firstLogged: Day(2026, 1, 1),
        goalAmount: 1000000,
      )!;
    }

    const lead = 'If it goes like your last 3 months:';
    expect(rangeText(texts, range(2340000), rupees), (
      lead: lead,
      text: '₹3,000 to ₹9,500 left at the end',
      amounts: '₹3,000 to ₹9,500',
    ));
    expect(rangeText(texts, range(1840000), rupees), (
      lead: lead,
      text: 'from ₹2,000 over to ₹4,500 left',
      amounts: '₹2,000 over to ₹4,500',
    ));
    expect(rangeText(texts, range(1190000), rupees), (
      lead: lead,
      text: '₹2,000 to ₹8,500 over',
      amounts: '₹2,000 to ₹8,500',
    ));
    expect(
      rangeText(
        texts,
        range(2340000, logged: const [true, true, false, true]),
        rupees,
      ).lead,
      'If it goes like 3 earlier months:',
    );
    expect(rangeDetails(texts, range(2340000), rupees), [
      'In the last 19 days of those months you spent ₹13,900 to ₹20,400. '
          'Your open bills are already taken off.',
      'This is before the ₹10,000 you plan for goals.',
    ]);
  });

  testWidgets('better amounts for a new month', (tester) async {
    await start(tester);
    ({String chip, String? reason}) said(
      AmountReason reason, {
      List<int> outOf = const [],
    }) => betterAmountText(
      context,
      BetterAmount(288000, reason, outOf: outOf),
      rupees,
      to: calendar.after(april),
    );
    expect(said(AmountReason.sameTwice), (
      chip: 'Use ₹2,880',
      reason: 'You paid this the last 2 times',
    ));
    expect(
      said(AmountReason.middle, outOf: [275000, 288000, 390000]).reason,
      'The middle of your last 3: ₹2,750, ₹2,880, ₹3,900',
    );
    expect(said(AmountReason.season).reason, 'It was that last May');
    expect(said(AmountReason.lastPaid), (
      chip: 'Use ₹2,880, what you paid',
      reason: null,
    ));
  });

  testWidgets('yearly costs that come up', (tester) async {
    await start(tester);
    ({String title, String reason}) said(
      Day paidOn, {
      int years = 1,
      Day? today,
    }) => comingUpText(
      context,
      YearlyCost(
        id: 'id',
        about: 'id',
        name: 'Car insurance',
        amount: 1420000,
        paidOn: paidOn,
        years: years,
      ),
      rupees,
      today: today ?? testToday,
    );
    expect(said(Day(2026, 6, 12)), (
      title: 'Car insurance may come around 12 Jun. It was ₹14,200 last year.',
      reason: 'Because you paid this in June last year.',
    ));
    expect(
      said(Day(2026, 6, 12), years: 2).reason,
      'Because you paid this in June in the last 2 years.',
    );
    expect(said(Day(2027, 1, 20), today: Day(2027, 11, 20)), (
      title: 'Car insurance may come around 20 Jan. It was ₹14,200 last time.',
      reason: 'Because you paid this in January this year.',
    ));
  });

  testWidgets('what a search found', (tester) async {
    await start(tester);
    String said(int count, {Day? last, MoneyFormat? format}) => foundText(
      context,
      ActivityFound(
        rows: const [],
        count: count,
        lastTime: last == null
            ? null
            : ActivityRow(
                kind: LogKind.expense,
                id: 'a',
                day: last,
                monthId: '2027-04',
                amount: 150000,
                text: 'Petrol',
                categoryId: null,
                fromGoal: 0,
                cameBack: 0,
                goalId: null,
              ),
      ),
      format ?? rupees,
      text: ' petorl ',
      today: testToday,
    );
    expect(said(0), 'Nothing found for “petorl”');
    expect(said(1), '1 found');
    expect(
      said(14, last: Day(2027, 4, 12)),
      '14 found. Last time: 12\u00A0Apr, ₹1,500',
    );
    expect(
      said(14, last: Day(2026, 4, 12)),
      '14 found. Last time: 12\u00A0Apr\u00A02026, ₹1,500',
    );
    expect(
      said(14, last: Day(2027, 4, 12), format: hidden),
      '14 found. Last time: 12\u00A0Apr',
    );
  });
}
