import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/activity_store.dart';
import 'package:spendlight/data/stores/category_store.dart';
import 'package:spendlight/data/stores/goal_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/bill_rhythm.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/double_check.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/suggestions.dart';
import 'package:spendlight/domain/what_it_leaves.dart';
import 'package:spendlight/state/cloud.dart';
import 'package:spendlight/state/entry_hints.dart';
import 'package:spendlight/state/goals.dart';
import 'package:spendlight/state/month_hints.dart';
import 'package:spendlight/state/providers.dart';
import 'package:spendlight/state/search.dart';
import 'package:spendlight/state/suggestions.dart';

import '../app/pump_app.dart';
import '../data/settle.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);
final march = calendar.before(april);
final february = calendar.before(march);

class SetToday extends TodayNotifier {
  static Day day = testToday;

  @override
  Day build() => day;
}

/// The providers on a real database, listened to the way pages do it.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late LedgerStore store;
  late SettingsStore settings;
  late ProviderContainer container;

  SuggestionActions actions() => container.read(suggestionActionsProvider);

  // The app does this when it starts.
  setUpAll(initializeDateFormatting);
  setUp(() async {
    SetToday.day = testToday;
    db = memoryDatabase();
    store = LedgerStore(db);
    settings = SettingsStore(db);
    await settings.setCurrency('INR');
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        databaseProvider.overrideWithValue(db),
        cloudConfigProvider.overrideWithValue(null),
        googleAccountProvider.overrideWithValue(null),
        todayProvider.overrideWith(SetToday.new),
        deviceLocaleProvider.overrideWithValue(const Locale('en', 'IN')),
        clockProvider.overrideWithValue(() => DateTime(2027, 4, 12, 8)),
        firstFrameProvider.overrideWithValue(const AsyncData(null)),
      ],
    );
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  /// Lets every stream say what it has to say.
  Future<void> settle() => settleStreams();

  /// Keeps [provider] in use, as a page would, and returns how to read it.
  Future<T Function()> show<T>(ProviderListenable<T> provider) async {
    final shown = container.listen(provider, (_, _) {});
    await settle();
    return shown.read;
  }

  Future<String> spend(
    String note,
    int amount,
    Day day, {
    String category = 'builtin-utilities',
    int? hour,
  }) => store.addEntry(
    amount: amount,
    day: day,
    calendar: calendar,
    categoryId: category,
    note: note,
    recordedAt: DateTime(
      day.year,
      day.month,
      day.day,
      hour ?? 12,
    ).millisecondsSinceEpoch,
  );

  Future<String> bill(
    String name,
    int planned, {
    Period? period,
    int? dueDay = 10,
    String category = 'builtin-utilities',
  }) => store.addFixed(
    period: period ?? april,
    calendar: calendar,
    name: name,
    planned: planned,
    categoryId: category,
    dueDay: dueDay,
  );

  Future<void> salary() =>
      store.setSalary(6000000, period: february, onlyThisMonth: false);

  /// Paid by hand on the 5th of three months.
  Future<void> threeTimes(String note, int amount, {String? category}) async {
    for (final month in [february, march, april]) {
      await spend(
        note,
        amount,
        month.start.addDays(4),
        category: category ?? 'builtin-health',
      );
    }
  }

  /// Decides about last month's money, so that no other row is in the way.
  Future<void> nothingElse() async {
    for (final month in [march, april]) {
      final data = await store.month(month, calendar);
      if (data.undecidedCarry(testToday) case final left?) {
        await store.decideCarry(month, decidedOn: left, carryIn: 0);
      }
    }
  }

  /// Leaves the app and comes back.
  Future<void> reopen() async {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged(state);
    }
    await settle();
  }

  group('Month card', () {
    test(
      'a bill counted twice shows beside another row, the rest waits',
      () async {
        await salary();
        await threeTimes('Gym', 120000);
        await bill('Electricity', 250000);
        await spend('electricity', 248000, Day(2027, 4, 8));
        final card = await show(monthCardProvider);
        expect(
          (await store.month(april, calendar)).undecidedCarry(testToday),
          isNotNull,
        );
        final CountedTwiceCard(:pair, :category) = card() as CountedTwiceCard;
        expect((pair.bill.name, pair.expense.amount), ('Electricity', 248000));
        expect(category!.builtIn, 'utilities');

        await actions().turn(SuggestionKind.bills, on: false);
        await settle();
        expect(card(), isNull);
        await nothingElse();
        await settle();
        expect((card() as MonthlyCard).expense.label, 'Gym');
      },
    );

    test('yes ticks the bill, and the next one waits for the app to be opened '
        'again', () async {
      await salary();
      await bill('Electricity', 250000);
      await bill('Water', 50000);
      await spend('electricity', 248000, Day(2027, 4, 8));
      await spend('water', 50000, Day(2027, 4, 7));
      await nothingElse();
      final card = await show(monthCardProvider);
      final left = (await store.month(april, calendar)).summary(testToday).left;

      final undo = await actions().samePayment(
        (card() as CountedTwiceCard).pair,
      );
      await settle();
      expect(card(), isNull);
      final data = await store.month(april, calendar);
      expect(data.summary(testToday).left, left + 250000);
      expect(
        data.fixed.firstWhere((item) => item.name == 'Electricity').status,
        FixedStatus.paid,
      );

      await reopen();
      expect((card() as CountedTwiceCard).pair.bill.name, 'Water');

      await undo!();
      expect(
        (await store.month(april, calendar)).summary(testToday).left,
        left,
      );
    });

    test('nothing is done when the bill was ticked meanwhile', () async {
      await salary();
      final id = await bill('Electricity', 250000);
      await spend('electricity', 248000, Day(2027, 4, 8));
      final card = await show(monthCardProvider);
      final pair = (card() as CountedTwiceCard).pair;
      await store.markPaid(id);
      expect(await actions().samePayment(pair), isNull);
    });

    test('no is remembered, also while typing', () async {
      await salary();
      await bill('Electricity', 250000);
      await spend('electricity', 248000, Day(2027, 4, 8));
      final card = await show(monthCardProvider);
      await actions().notSamePayment((card() as CountedTwiceCard).pair);
      await reopen();
      expect(card(), isNull);
      final hint = await show(
        entryHintProvider(_typing(amount: 250000, note: 'electricity')),
      );
      expect(hint(), isNot(isA<BillHint>()));
    });

    test('after an answer nothing more until the next day', () async {
      await salary();
      await threeTimes('Gym', 120000);
      await spend('Car insurance', 1420000, Day(2027, 4, 9));
      await nothingElse();
      final card = await show(monthCardProvider);
      final gym = (card() as MonthlyCard).expense;
      final left = (await store.month(april, calendar)).summary(testToday).left;

      // Not even for a moment, while one table is read before the other.
      final seen = <MonthCard?>[];
      container.listen(monthCardProvider, (_, next) => seen.add(next));
      final undo = await actions().makeFixed(gym);
      await settle();
      expect(card(), isNull);
      expect(seen, everyElement(isNull));
      await reopen();
      expect(card(), isNull);
      var data = await store.month(april, calendar);
      expect(data.fixed.single.name, 'Gym');
      expect(data.summary(testToday).left, left);

      SetToday.day = testToday.addDays(1);
      container.invalidate(todayProvider);
      await settle();
      final cost = (card() as YearlyCard).cost;
      expect((cost.name, cost.years), ('Car insurance', 0));
      await actions().settleYearly(cost);
      await settle();
      expect(card(), isNull);
      expect((await settings.suggestions()).answeredOn, SetToday.day);

      await undo!();
      data = await store.month(april, calendar);
      expect(data.fixed, isEmpty);
      expect(data.summary(testToday).left, left);
    });

    test('school fees every three months become such a bill', () async {
      await salary();
      final days = [Day(2026, 10, 7), Day(2027, 1, 8), Day(2027, 4, 9)];
      for (final day in days) {
        await spend('School fees', 1200000, day);
      }
      await nothingElse();
      final card = await show(monthCardProvider);
      final fees = (card() as MonthlyCard).expense;
      expect((fees.every, fees.dueDay), (3, 8));
      final left = (await store.month(april, calendar)).summary(testToday).left;

      final undo = await actions().makeFixed(fees);
      await settle();
      final data = await store.month(april, calendar);
      final bill = data.fixed.single;
      expect((bill.name, bill.dueDate), ('School fees', Day(2027, 4, 8)));
      expect(data.summary(testToday).left, left);
      final seldom = (await store.billsWithRhythm()).single;
      expect(seldom.nextFrom(testToday), Day(2027, 7, 8));
      expect((await store.month(calendar.after(april), calendar)).fixed, []);

      await undo!();
      // Not even kept for July.
      expect(await store.billsWithRhythm(), isEmpty);
      expect((await store.month(april, calendar)).entries, isNotEmpty);
      expect((await store.month(april, calendar)).fixed, isEmpty);
    });

    test('nothing takes the place of a card that was just answered', () async {
      await salary();
      await threeTimes('Gym', 120000);
      // Or the balance would be asked about.
      await spend('Milk', 6000, Day(2027, 4, 10));
      await nothingElse();
      final card = await show(monthCardProvider);
      await actions().notMonthly((card() as MonthlyCard).expense);
      await bill('Electricity', 250000);
      await spend('electricity', 248000, Day(2027, 4, 8));
      await settle();
      expect(card(), isNull);
      // A wrong number does not wait for the next day.
      await reopen();
      expect(card(), isA<CountedTwiceCard>());
    });

    test('is the same question after something else was saved', () async {
      await salary();
      await bill('Electricity', 250000);
      await spend('electricity', 248000, Day(2027, 4, 8));
      final card = await show(monthCardProvider);
      final id = card()!.id;
      await spend('Milk', 6000, Day(2027, 4, 10));
      await settle();
      expect(card()!.id, id);
    });

    test('stops, and comes back with Undo', () async {
      await salary();
      await threeTimes('Gym', 120000);
      await spend('Car insurance', 1420000, Day(2027, 4, 9));
      await nothingElse();
      final card = await show(monthCardProvider);
      final undo = await actions().stop({SuggestionKind.monthly}, isCard: true);
      await settle();
      // Not the next question either.
      expect(card(), isNull);
      expect(
        (await settings.suggestions()).wants(SuggestionKind.monthly),
        isFalse,
      );
      await undo();
      await settle();
      expect(card(), isA<MonthlyCard>());
    });

    test('Undo turns on only what was on', () async {
      await actions().turn(SuggestionKind.amounts, on: false);
      final undo = await actions().stop({
        SuggestionKind.amounts,
        SuggestionKind.monthly,
      });
      await undo();
      expect((await settings.suggestions()).off, {SuggestionKind.amounts});
    });

    test('a No is asked again only when that is wanted', () async {
      await salary();
      await threeTimes('Gym', 120000);
      // Or the balance would be asked about.
      await spend('Milk', 6000, Day(2027, 4, 10));
      await nothingElse();
      final card = await show(monthCardProvider);
      await actions().notMonthly((card() as MonthlyCard).expense);
      SetToday.day = testToday.addDays(1);
      container.invalidate(todayProvider);
      await reopen();
      expect(card(), isNull);
      await actions().askAgain();
      await settle();
      expect(card(), isA<MonthlyCard>());
    });

    test(
      'is empty for another month and reads nothing when all is off',
      () async {
        await salary();
        await bill('Electricity', 250000);
        await spend('electricity', 248000, Day(2027, 4, 8));
        for (final kind in [...cardKinds, SuggestionKind.usual]) {
          await actions().turn(kind, on: false);
        }
        final card = await show(monthCardProvider);
        expect(card(), isNull);
        expect(container.read(historyProvider.exists), isFalse);
        await actions().turn(SuggestionKind.bills, on: true);
        await settle();
        expect(card(), isNotNull);
        container.read(monthOffsetProvider.notifier).move(-1);
        await settle();
        expect(card(), isNull);
      },
    );
  });

  group('the row while adding', () {
    Future<EntryHint?> hint(Typing typing) async =>
        (await show(entryHintProvider(typing)))();

    Future<void> chai() async {
      for (var ago = 1; ago <= 5; ago++) {
        await spend(
          'Chai',
          2000,
          testToday.addDays(-ago),
          category: 'builtin-eatingOut',
          hour: 8,
        );
      }
    }

    test('one thing at a time', () async {
      await chai();
      await bill('Chai club', 2000);
      await show(historyProvider);
      final usual = await hint(_typing()) as UsualHint;
      expect(usual.chips.single.usual.amount, 2000);
      expect(usual.chips.single.category.builtIn, 'eatingOut');

      expect(
        (await hint(
          _typing(amount: 2000, note: 'Ch', isNoteOpen: true),
        ) as NotesHint).notes,
        ['Chai'],
      );
      expect(
        (await hint(_typing(amount: 2000, note: 'Chai')) as BillHint).bill.name,
        'Chai club',
      );
      final category =
          await hint(_typing(amount: 500, note: 'Chai')) as CategoryHint;
      expect(category.category.builtIn, 'eatingOut');
      expect(category.remembered.times, 5);

      // Before an amount only where a button saves, and not when it is chosen.
      expect(await hint(_typing(note: 'Chai')), isNull);
      expect(
        await hint(_typing(note: 'Chai', hasButton: true)),
        isA<CategoryHint>(),
      );
      expect(
        await hint(
          _typing(
            note: 'Chai',
            hasButton: true,
            categoryId: 'builtin-eatingOut',
          ),
        ),
        isNull,
      );
      expect(await hint(_typing(hasGoal: true)), isNull);
    });

    test('a single one can be refused, and a kind turned off', () async {
      await chai();
      await show(historyProvider);
      final typing = _typing(amount: 500, note: 'Chai');
      final shown = await show(entryHintProvider(typing));
      await actions().notFor((shown() as CategoryHint).remembered);
      await settle();
      expect(shown(), isNull);
      // Nobody can read the note in what is stored.
      final stored = await db
          .customSelect("SELECT value FROM settings WHERE key = 'suggestions'")
          .getSingle();
      expect(stored.read<String>('value').toLowerCase(), isNot(contains('ch')));

      final usual = await show(entryHintProvider(_typing()));
      final undo = await actions().stop({SuggestionKind.usual});
      await settle();
      expect(usual(), isNull);
      await undo();
      await settle();
      await actions().hideUsual((usual() as UsualHint).chips.single.usual);
      await settle();
      expect(usual(), isNull);
    });

    test('chips stay as they were when the sheet opened', () async {
      await chai();
      // Nothing was read yet, so this time there are none.
      final early = container.listen(entryHintProvider(_typing()), (_, _) {});
      await settle();
      expect(early.read(), isNull);
      early.close();
      await show(historyProvider);

      final late = await show(entryHintProvider(_typing()));
      expect(late(), isA<UsualHint>());
      await spend('Chai', 2000, testToday);
      await settle();
      // It would be gone, having been added as often as usual.
      expect(late(), isA<UsualHint>());
    });

    test('chips are ready on whatever month the screen shows', () async {
      await chai();
      for (final kind in cardKinds) {
        await actions().turn(kind, on: false);
      }
      container.read(monthOffsetProvider.notifier).move(-1);
      final card = await show(monthCardProvider);
      expect(card(), isNull);
      expect(await hint(_typing()), isA<UsualHint>());
    });

    test('nothing else shows before a bill is known', () async {
      await chai();
      await bill('Chai club', 2000);
      await show(historyProvider);
      await show(choicesProvider);
      final seen = <EntryHint?>[];
      container.listen(
        entryHintProvider(_typing(amount: 2000, note: 'Chai')),
        (_, next) => seen.add(next),
        fireImmediately: true,
      );
      await settle();
      expect(seen.nonNulls, everyElement(isA<BillHint>()));
      expect(seen.last, isNotNull);
    });

    test('is the same thing after one more key', () async {
      await chai();
      await show(historyProvider);
      final one = await hint(_typing(amount: 50, note: 'Chai'));
      final two = await hint(_typing(amount: 500, note: 'Chai'));
      expect(two, isNot(same(one)));
      expect(two!.id, one!.id);
    });

    test('hidden amounts leave no chip that is only an amount', () async {
      for (var ago = 1; ago <= 5; ago++) {
        await spend('', 6000, testToday.addDays(-ago));
      }
      await show(historyProvider);
      final usual = await show(entryHintProvider(_typing()));
      expect(usual(), isA<UsualHint>());
      await settings.setHideAmounts(true);
      await settle();
      expect(usual(), isNull);
    });

    test('a renamed category means something else', () async {
      await show(historyProvider);
      final typing = _typing(amount: 500, note: 'medicine');
      final shown = await show(entryHintProvider(typing));
      expect((shown() as CategoryHint).category.builtIn, 'health');
      await CategoryStore(
        db,
      ).update('builtin-health', name: 'Gym', bucket: Bucket.want, icon: null);
      await settle();
      expect(shown(), isNull);
    });

    test('ticking a bill adds nothing, and Undo opens it', () async {
      await salary();
      await bill('Internet', 100000);
      await show(historyProvider);
      final shown =
          await hint(_typing(amount: 110000, note: 'internet')) as BillHint;
      final undo = await actions().tick(shown.bill, amount: 110000);
      var data = await store.month(april, calendar);
      expect(data.entries, isEmpty);
      expect(data.fixed.single.actual, 110000);
      await undo();
      data = await store.month(april, calendar);
      expect(data.fixed.single.status, FixedStatus.open);
    });

    test('what is there already', () async {
      await spend('Bus', 4500, testToday, hour: 13);
      await show(historyProvider);
      await show(choicesProvider);
      final data = await store.month(april, calendar);
      AlreadyThere? repeated() => actions().repeated(
        data,
        amount: 4500,
        note: 'bus',
        categoryId: 'builtin-transport',
        day: testToday,
      );
      expect((repeated() as AlreadyAdded).expense.minuteOfDay, 13 * 60);
      await actions().turn(SuggestionKind.twice, on: false);
      await settle();
      expect(repeated(), isNull);
    });

    test('what it leaves, unless hidden or off', () async {
      await salary();
      final leaves = await show(
        whatItLeavesProvider((
          amount: 100000,
          day: testToday,
          fromGoal: 0,
          categoryId: null,
          lending: 0,
        )),
      );
      expect(leaves()!.kind, Leaves.enough);
      expect(leaves()!.left, 5900000);
      // It is about this month, whichever one is on the screen.
      container.read(monthOffsetProvider.notifier).move(-1);
      await settle();
      expect(leaves()!.left, 5900000);
      await settings.setHideAmounts(true);
      await settle();
      expect(leaves(), isNull);
      await settings.setHideAmounts(false);
      await actions().turn(SuggestionKind.leaves, on: false);
      await settle();
      expect(leaves(), isNull);
    });

    test('others with the same note are offered once', () async {
      final id = await spend('Blinkit', 100, Day(2027, 4, 2));
      await spend('blinkit', 200, Day(2027, 4, 3));
      Future<MoreToMove?> move(String category) async {
        final before = (await store.entry(id))!;
        await store.updateEntry(
          id,
          amount: before.amount,
          day: before.day,
          calendar: calendar,
          categoryId: category,
          note: before.note,
        );
        return actions().moreToMove(before);
      }

      await actions().turn(SuggestionKind.notes, on: false);
      expect(await move('builtin-shopping'), isNull);
      await actions().turn(SuggestionKind.notes, on: true);
      expect(await move('builtin-utilities'), isNull);
      final more = (await move('builtin-groceries'))!;
      expect((more.ids.length, more.note), (1, 'Blinkit'));
      expect((more.from, more.to), ('builtin-utilities', 'builtin-groceries'));
      expect(more.month, april);

      final (:moved, :undo) = (await actions().moveToo(more))!;
      expect(moved, 1);
      final categories = {
        for (final entry in (await store.month(april, calendar)).entries)
          entry.categoryId,
      };
      expect(categories, {'builtin-groceries'});
      expect(await actions().moveToo(more), isNull);
      await undo();
      expect(await move('builtin-utilities'), isNull);
      expect(await move('builtin-groceries'), isNull);
    });
  });

  group('how the month may end', () {
    Future<void> months() async {
      final first = calendar.step(april, -4);
      await store.setSalary(6000000, period: first, onlyThisMonth: false);
      for (var ago = 4; ago >= 1; ago--) {
        final month = calendar.step(april, -ago);
        for (var day = 0; day < month.length; day++) {
          await spend('Food', 100000 + ago * 1000, month.start.addDays(day));
        }
      }
      await spend('Food', 100000, Day(2027, 4, 3));
    }

    test('shows for this month, unless hidden or off', () async {
      await months();
      final range = await show(monthRangeProvider);
      expect(range(), isNotNull);
      expect(range()!.days, 19);
      container.read(monthOffsetProvider.notifier).move(-1);
      await settle();
      expect(range(), isNull);
      container.read(monthOffsetProvider.notifier).toCurrent();
      await settings.setHideAmounts(true);
      await settle();
      expect(range(), isNull);
      await settings.setHideAmounts(false);
      await settle();
      expect(range(), isNotNull);
      await actions().stop({SuggestionKind.range});
      await settle();
      expect(range(), isNull);
    });
  });

  group('a new month', () {
    final may = calendar.after(april);
    final copying = (from: april, to: may);

    test('offers what was added by hand, but no bill of the list', () async {
      await salary();
      await threeTimes('Gym', 120000);
      await threeTimes('Tuition', 300000, category: 'builtin-family');
      final also = await show(alsoPaidProvider(copying));
      expect([for (final e in also()) e.label], ['Tuition', 'Gym']);
      await actions().notMonthly(also().last);
      await settle();
      expect([for (final e in also()) e.label], ['Tuition']);
      await actions().turn(SuggestionKind.monthly, on: false);
      await settle();
      expect(also(), isEmpty);
      await actions().turn(SuggestionKind.monthly, on: true);
      await bill('Tuition fees', 100);
      container.invalidate(copySourcesProvider(april));
      await settle();
      expect(also(), isEmpty);
    });

    test('knows what was really paid, unless hidden or off', () async {
      await store.markPaid(await bill('Internet', 100000), actual: 109900);
      final payments = await show(billPaymentsProvider(copying));
      expect(payments().value!.values.single.single.actual, 109900);
      await settings.setHideAmounts(true);
      await settle();
      expect(payments().value, isEmpty);
      await settings.setHideAmounts(false);
      await settle();
      expect(payments().value, isNotEmpty);
      await actions().turn(SuggestionKind.amounts, on: false);
      await settle();
      expect(payments().value, isEmpty);
    });
  });

  test('yearly costs come up until they are settled or planned', () async {
    await salary();
    await store.addEntry(
      amount: 1420000,
      day: Day(2026, 6, 12),
      calendar: calendar,
      categoryId: 'builtin-transport',
      note: 'Car insurance',
    );
    final coming = await show(comingUpProvider);
    final cost = coming().single;
    expect(
      (cost.name, cost.next(testToday)),
      ('Car insurance', Day(2027, 6, 12)),
    );
    final goal = await container
        .read(goalStoreProvider)
        .add(name: 'Car insurance', type: GoalType.yearly, target: 1420000);
    await settle();
    expect(coming(), isEmpty);
    await GoalStore(db).deleteIfUnused(goal);
    await settle();
    expect(coming(), hasLength(1));
    await actions().settleYearly(cost);
    await settle();
    expect(coming(), isEmpty);
    // Only a card of the Month screen makes that one wait.
    expect((await settings.suggestions()).answeredOn, isNull);
    expect(container.read(hasAnsweredProvider), isFalse);
  });

  test('a cost that is a yearly bill is no surprise', () async {
    await salary();
    for (final day in [Day(2026, 6, 12), testToday]) {
      await store.addEntry(
        amount: 1420000,
        day: day,
        calendar: calendar,
        categoryId: 'builtin-transport',
        note: day == testToday ? 'Property tax' : 'Car insurance',
      );
    }
    final coming = await show(comingUpProvider);
    final card = await show(monthCardProvider);
    expect(coming(), hasLength(1));
    expect(card(), isA<YearlyCard>());
    for (final (name, first) in [
      ('Car insurance', Day(2027, 6, 12)),
      ('Property tax', Day(2028, 4, 12)),
    ]) {
      await store.addFixed(
        period: april,
        calendar: calendar,
        name: name,
        planned: 1420000,
        categoryId: 'builtin-transport',
        rhythm: BillRhythm(BillRepeat.month, 12, first),
      );
    }
    await settle();
    expect(coming(), isEmpty);
    expect(card(), isNull);
  });

  test(
    'a yearly cost stops coming up once it is paid, or turned off',
    () async {
      await salary();
      await store.addEntry(
        amount: 1420000,
        day: Day(2026, 5, 2),
        calendar: calendar,
        categoryId: 'builtin-transport',
        note: 'Car insurance',
      );
      final coming = await show(comingUpProvider);
      expect(coming(), hasLength(1));
      final undo = await actions().stop({SuggestionKind.yearly});
      await settle();
      expect(coming(), isEmpty);
      await undo();
      await settle();
      expect(coming(), hasLength(1));
      await spend('car insurance', 1500000, testToday);
      await settle();
      expect(coming(), isEmpty);
    },
  );

  group('search', () {
    Future<ActivityFound> find(String text, {int limit = 100}) async {
      final found = await show(
        activitySearchProvider((text: text, limit: limit)),
      );
      for (var i = 0; i < 50 && found().isLoading; i++) {
        await settle();
      }
      return found().requireValue;
    }

    test('reads names, months and amounts as they are shown', () async {
      await spend('Petrol', 150000, Day(2027, 4, 2));
      await spend('Petrol', 90000, Day(2027, 3, 2));
      await spend('Milk', 6000, Day(2027, 4, 2), category: 'builtin-groceries');
      expect((await find('petrol april')).count, 1);
      expect((await find('groc')).rows.single.text, 'Milk');
      expect((await find('over 1,000')).rows.single.amount, 150000);
      expect((await find('petrol')).lastTime!.day, Day(2027, 4, 2));
      final one = (await find('petrol', limit: 1));
      expect((one.rows.length, one.count), (1, 2));
      await settings.setHideAmounts(true);
      expect((await find('1500')).count, 0);
    });

    test('offers the notes used most, unless that is off', () async {
      for (var ago = 1; ago <= 3; ago++) {
        await spend('Petrol', 100, testToday.addDays(-ago));
      }
      final often = await show(oftenSearchedProvider);
      expect(often().single, (key: 'petrol', label: 'Petrol'));
      await actions().turn(SuggestionKind.notes, on: false);
      await settle();
      expect(often(), isEmpty);
    });
  });
}

Typing _typing({
  int amount = 0,
  String note = '',
  Day? day,
  String? categoryId,
  bool hasGoal = false,
  bool isNoteOpen = false,
  bool hasButton = false,
}) => (
  amount: amount,
  note: note,
  day: day ?? testToday,
  categoryId: categoryId,
  hasGoal: hasGoal,
  isNoteOpen: isNoteOpen,
  hasButton: hasButton,
);
