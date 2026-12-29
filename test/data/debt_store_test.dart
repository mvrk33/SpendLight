import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/files/csv_store.dart';
import 'package:spendlight/data/stores/activity_store.dart';
import 'package:spendlight/data/stores/debt_store.dart';
import 'package:spendlight/data/stores/goal_store.dart';
import 'package:spendlight/data/stores/history_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/activity_search.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/csv_codec.dart';
import 'package:spendlight/domain/debts.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/month_rules.dart';

import 'settle.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(Day(2027, 4, 1));
final today = Day(2027, 4, 12);

void main() {
  late AppDatabase db;
  late LedgerStore ledger;
  late DebtStore store;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    ledger = LedgerStore(db);
    store = DebtStore(db);
    await ledger.setSalary(60000, period: april, onlyThisMonth: false);
  });
  tearDown(() => db.close());

  Future<MonthSummary> month([Period? period]) async =>
      (await ledger.month(period ?? april, calendar)).summary(today);

  Future<String> add(
    DebtMoveKind kind,
    int amount, {
    String name = 'Ravi',
    Day? day,
    bool counts = true,
    String note = '',
  }) => store.add(
    name: name,
    kind: kind,
    amount: amount,
    day: day ?? today,
    calendar: calendar,
    countsInMonth: counts,
    note: note,
  );

  Future<Map<String, int>> balances() async => {
    for (final view in await store.all()) view.person.name: view.balance,
  };

  Future<String> spend(
    int typed,
    BillSplit? split, {
    Day? day,
    String note = 'Dinner',
    int? recordedAt,
    String? goalId,
    int fromGoal = 0,
  }) {
    final parts = split?.of(typed);
    return ledger.addEntry(
      amount: parts?.own ?? typed,
      day: day ?? today,
      calendar: calendar,
      categoryId: 'builtin-eatingOut',
      note: note,
      recordedAt: recordedAt,
      goalId: goalId,
      fromGoal: fromGoal,
      owed: parts?.owed ?? const [],
    );
  }

  Future<void> change(String id, int typed, BillSplit? split, {Day? day}) {
    final parts = split?.of(typed);
    return ledger.updateEntry(
      id,
      amount: parts?.own ?? typed,
      day: day ?? today,
      calendar: calendar,
      categoryId: 'builtin-eatingOut',
      note: 'Dinner',
      owed: parts?.owed ?? const [],
    );
  }

  group('one at a time', () {
    test('lending takes money without spending it, and back again', () async {
      await add(DebtMoveKind.lent, 500);
      var s = await month();
      expect((s.left, s.spent, s.billsAndSpending), (59500, 0, 0));
      expect(s.byCategory, isEmpty);
      await add(DebtMoveKind.gotBack, 200);
      s = await month();
      expect((s.left, s.extraIncome), (59700, 0));
      expect(await balances(), {'Ravi': 300});
      await add(DebtMoveKind.borrowed, 1000, name: 'Anu');
      expect((await month()).left, 60700);
      expect(await balances(), {'Anu': -1000, 'Ravi': 300});
    });

    test('what was owed before leaves the month alone', () async {
      await add(DebtMoveKind.lent, 5000, counts: false);
      expect((await month()).left, 60000);
      expect(await balances(), {'Ravi': 5000});
      // Getting it back is money that was not there.
      await add(DebtMoveKind.gotBack, 5000);
      expect((await month()).left, 65000);
    });

    test('settling closes everything, and Undo opens it again', () async {
      await add(DebtMoveKind.lent, 500);
      await add(DebtMoveKind.lent, 70);
      final id = (await store.all()).single.person.id;
      final move = await store.settle(id, day: today, calendar: calendar);
      expect(await balances(), {'Ravi': 0});
      expect((await month()).left, 60000);
      expect(await store.settle(id, day: today, calendar: calendar), isNull);
      await store.remove(move!);
      expect(await balances(), {'Ravi': 570});
      await store.restore(move);
      expect(await balances(), {'Ravi': 0});
    });

    test('a change can move to another month', () async {
      final id = await add(DebtMoveKind.lent, 500);
      final march = calendar.before(april);
      await store.update(
        id,
        kind: DebtMoveKind.borrowed,
        amount: 80,
        day: march.lastDay,
        calendar: calendar,
        note: 'Taxi',
        countsInMonth: true,
      );
      expect((await month()).left, 60000);
      expect((await month(march)).lent, -80);
      final data = (await store.one((await store.all()).single.person.id))!;
      expect((data.balance, data.moves.single.note), (-80, 'Taxi'));
    });
  });

  group('people', () {
    test('the same name is the same person', () async {
      await add(DebtMoveKind.lent, 500);
      await add(DebtMoveKind.lent, 1, name: ' ravi ');
      expect(await balances(), {'Ravi': 501});
    });

    test('are gone with their last line, and back with it', () async {
      final id = await add(DebtMoveKind.lent, 500);
      final person = (await store.all()).single.person.id;
      await store.remove(id);
      expect(await store.all(), isEmpty);
      expect(await store.one(person), isNull);
      // Then the clean-up can forget the name.
      expect((await store.person(person))!.deletedAt, isNotNull);
      await store.restore(id);
      expect(await balances(), {'Ravi': 500});
    });

    test('who owes something cannot be taken out of the list', () async {
      final first = await add(DebtMoveKind.lent, 500);
      final id = (await store.all()).single.person.id;
      await expectLater(
        store.removePerson(id),
        throwsA(isA<NotSettledException>()),
      );
      await store.settle(id, day: today, calendar: calendar);
      await store.removePerson(id);
      expect(await store.all(), isEmpty);
      // The months keep what happened.
      expect((await month()).left, 60000);
      expect(await ActivityStore(db).latest(9), hasLength(2));
      await store.restorePerson(id);
      expect(await balances(), {'Ravi': 0});
      await store.removePerson(id);
      // Changing the past opens it again.
      await store.remove(first);
      expect(await balances(), {'Ravi': -500});
    });

    test('a name that was used before brings the past back', () async {
      await add(DebtMoveKind.lent, 500);
      final id = (await store.all()).single.person.id;
      await store.settle(id, day: today, calendar: calendar);
      await store.removePerson(id);
      await add(DebtMoveKind.lent, 20, name: 'RAVI');
      expect((await store.one(id))!.moves, hasLength(3));
    });

    test('who came back with a line leaves with it', () async {
      await add(DebtMoveKind.lent, 500);
      final id = (await store.all()).single.person.id;
      await store.settle(id, day: today, calendar: calendar);
      await store.removePerson(id);
      // Undo tells them apart by the time, and nobody is this quick.
      Future<void> pause() =>
          Future<void>.delayed(const Duration(milliseconds: 5));
      await pause();
      await store.remove(await add(DebtMoveKind.lent, 200));
      expect(await store.all(), isEmpty);

      // Not when there was more since.
      await pause();
      final first = await add(DebtMoveKind.lent, 200);
      await pause();
      await add(DebtMoveKind.lent, 300);
      await add(DebtMoveKind.gotBack, 300);
      await store.remove(first);
      expect(await balances(), {'Ravi': 0});
    });

    test('two of them never get the same name', () async {
      await add(DebtMoveKind.lent, 500);
      await add(DebtMoveKind.lent, 500, name: 'Anu');
      final anu = (await store.all())
          .firstWhere((p) => p.person.name == 'Anu')
          .person
          .id;
      await expectLater(
        store.rename(anu, ' ravi'),
        throwsA(isA<NameTakenException>()),
      );
      await store.rename(anu, ' anu  Rao ');
      expect((await balances()).keys, contains('anu Rao'));
    });
  });

  group('two people with one name', () {
    test('cannot come from a new name', () async {
      await add(DebtMoveKind.lent, 500);
      final first = (await store.all()).single.person.id;
      await store.settle(first, day: today, calendar: calendar);
      await store.removePerson(first);
      await add(DebtMoveKind.lent, 700, name: 'Ravi Kumar');
      final second = (await store.all()).single.person.id;
      await expectLater(
        store.rename(second, 'Ravi'),
        throwsA(isA<NameTakenException>()),
      );
      // Whoever has no past here never comes back.
      final gone = await add(DebtMoveKind.lent, 1, name: 'Anu');
      await store.remove(gone);
      await store.rename(second, 'Anu');
      expect(await balances(), {'Anu': 700});
    });

    test('are kept apart when a file has brought them in', () async {
      await add(DebtMoveKind.lent, 500);
      final first = (await store.all()).single.person.id;
      await db
          .into(db.people)
          .insert(PeopleCompanion.insert(id: 'other', name: 'Ravi'));
      await store.add(
        name: 'Ravi',
        personId: 'other',
        kind: DebtMoveKind.lent,
        amount: 700,
        day: today,
        calendar: calendar,
      );
      expect((await store.one(first))!.balance, 500);
      expect((await store.one('other'))!.balance, 700);
      await store.settle('other', day: today, calendar: calendar);
      expect((await store.one(first))!.balance, 500);
      expect((await store.one('other'))!.balance, 0);
    });
  });

  group('a bill that was split', () {
    const four = IPaid(['Anu', 'Ravi', 'Sam']);

    test('is spending for the own share only', () async {
      final id = await spend(1200, four);
      final s = await month();
      expect((s.left, s.spent, s.lent), (58800, 300, 900));
      expect(s.byCategory, {'builtin-eatingOut': 300});
      expect(await balances(), {'Sam': 300, 'Ravi': 300, 'Anu': 300});
      final moves = await db.select(db.debtMoves).get();
      final entry = (await ledger.entry(id))!;
      for (final move in moves) {
        expect((move.entryId, move.batchId), (id, id));
        expect((move.day, move.monthId), (entry.day, entry.monthId));
        expect(move.createdAt, entry.createdAt);
        expect(move.countsInMonth, isTrue);
      }
    });

    test('that a friend paid only counts once', () async {
      await spend(300, const SomeonePaid('Ravi'));
      final s = await month();
      // It is spent, but the money is still there.
      expect((s.left, s.spent, s.lent), (60000, 300, -300));
      final id = (await store.all()).single.person.id;
      await store.settle(id, day: today, calendar: calendar);
      final after = await month();
      expect((after.left, after.spent, after.lent), (59700, 300, 0));
    });

    test('leaves a friend out of the list when it comes back', () async {
      final id = await spend(1200, four);
      final ravi = (await store.all())
          .firstWhere((p) => p.person.name == 'Ravi')
          .person
          .id;
      await store.settle(ravi, day: today, calendar: calendar);
      await store.removePerson(ravi);
      final before = await balances();
      expect(before.keys, isNot(contains('Ravi')));

      final removed = await ledger.deleteEntry(id);
      expect(await balances(), {'Ravi': -300});
      await ledger.restoreEntries(removed);
      expect(await balances(), before);

      // Settled, but in the list until somebody takes him out.
      await store.restorePerson(ravi);
      // Undo tells them apart by the time, and nobody is this quick.
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await ledger.restoreEntries(await ledger.deleteEntry(id));
      expect(await balances(), {...before, 'Ravi': 0});
    });

    test('goes and comes back with its shares', () async {
      final id = await spend(1200, four);
      await ledger.saveMoneyBack(
        expenseId: id,
        amount: 100,
        day: today,
        calendar: calendar,
      );
      final removed = await ledger.deleteEntry(id);
      expect((await month()).left, 60000);
      expect(await store.all(), isEmpty);
      await ledger.restoreEntries(removed);
      final s = await month();
      expect((s.left, s.spent, s.lent), (58900, 200, 900));
      expect(await balances(), {'Sam': 300, 'Ravi': 300, 'Anu': 300});
    });

    test(
      'Undo does not bring back a share that was taken out before',
      () async {
        final id = await spend(1200, four);
        await change(id, 1200, const IPaid(['Anu']));
        await Future<void>.delayed(const Duration(milliseconds: 3));
        await ledger.restoreEntries(await ledger.deleteEntry(id));
        expect(await balances(), {'Anu': 600});
      },
    );

    test('money back is for the own share, and never more', () async {
      final id = await spend(1200, four);
      await expectLater(
        ledger.saveMoneyBack(
          expenseId: id,
          amount: 301,
          day: today,
          calendar: calendar,
        ),
        throwsA(isA<MoreCameBackException>()),
      );
      await ledger.saveMoneyBack(
        expenseId: id,
        amount: 300,
        day: today,
        calendar: calendar,
      );
      final s = await month();
      expect((s.spent, s.lent, s.left), (0, 900, 59100));
      // The own share cannot become smaller than that, and nothing changes.
      await expectLater(
        change(id, 1200, const IPaid(['Anu', 'Ravi', 'Sam', 'Zoe'])),
        throwsA(isA<MoreCameBackException>()),
      );
      expect(await balances(), hasLength(3));
    });

    test('changes keep the shares right', () async {
      final id = await spend(1200, four);
      final before = {
        for (final move in await db.select(db.debtMoves).get()) move.id,
      };
      await change(id, 2000, four);
      expect(await balances(), {'Sam': 500, 'Ravi': 500, 'Anu': 500});
      expect((await month()).left, 58000);
      // The same rows, so that nothing looks new.
      expect({
        for (final move in await db.select(db.debtMoves).get()) move.id,
      }, before);

      await change(id, 1000, const IPaid(['anu', 'Zoe'], amounts: [100, 400]));
      expect(await balances(), {'Anu': 100, 'Zoe': 400});
      expect((await month()).spent, 500);

      await change(id, 250, const SomeonePaid('Zoe'));
      expect(await balances(), {'Zoe': -250});
      expect((await month()).left, 60000);

      await change(id, 250, null);
      expect(await store.all(), isEmpty);
      expect((await month()).left, 59750);
    });

    test('another day takes the shares along', () async {
      final id = await spend(1200, four);
      final day = calendar.before(april).lastDay;
      // Whoever changes an expense without knowing of shares keeps them.
      await ledger.updateEntry(
        id,
        amount: 300,
        day: day,
        calendar: calendar,
        categoryId: 'builtin-fun',
        note: 'Cinema',
      );
      expect((await month()).left, 60000);
      final march = await month(calendar.before(april));
      expect((march.spent, march.lent), (300, 900));
      final ravi = (await store.all()).first.person.id;
      final move = (await store.one(ravi))!.moves.single;
      expect((move.note, move.row.day), ('Cinema', day));
    });

    test('stays on one side of a balance check', () async {
      await ledger.setSalaryState(
        SalaryState.received,
        period: april,
        receivedAt: 1,
      );
      await ledger.checkBalance(period: april, day: today, inHand: 58800);
      final check = (await ledger.month(april, calendar)).check!;
      await spend(1200, four, recordedAt: check.checkedAt);
      final s = await month();
      expect((s.untracked, s.left), (0, 58800));
      // Undo of a later one leaves that as it is.
      final id = await spend(400, four);
      expect((await month()).left, 58400);
      await ledger.deleteEntry(id);
      expect((await month()).left, 58800);
    });

    test('a goal can pay the own share', () async {
      final goals = GoalStore(db);
      final trip = await goals.add(
        name: 'Goa',
        type: GoalType.trip,
        target: 9000,
        opening: 1000,
      );
      await spend(1200, four, goalId: trip, fromGoal: 300);
      final s = await month();
      expect((s.spent, s.lent, s.left), (0, 900, 59100));
      expect((await goals.one(trip, april))!.balance, 700);
    });

    test('is never made into a bill', () async {
      final id = await spend(1200, four);
      expect(
        await ledger.moveSpendingToFixed(
          id,
          name: 'Dinner',
          dueDay: 5,
          calendar: calendar,
        ),
        isNull,
      );
      final bill = await ledger.addFixed(
        period: april,
        calendar: calendar,
        name: 'Dinner',
        planned: 300,
        categoryId: 'builtin-eatingOut',
      );
      expect(await ledger.payWithEntry(billId: bill, entryId: id), isNull);
      expect(await balances(), hasLength(3));
    });

    test('is changed with its expense only', () async {
      await spend(1200, four);
      final move = (await db.select(db.debtMoves).get()).first;
      await expectLater(store.remove(move.id), throwsStateError);
      await expectLater(
        store.update(
          move.id,
          kind: move.kind,
          amount: 5,
          day: today,
          calendar: calendar,
          note: '',
          countsInMonth: true,
        ),
        throwsStateError,
      );
      expect(await balances(), {'Sam': 300, 'Ravi': 300, 'Anu': 300});
    });

    test('an older file does not owe again what is spent by now', () async {
      final id = await spend(1200, const IPaid(['Anu']));
      final file = readCsv(
        await CsvStore(db)
            .export(currency: 'INR', categoryName: (c) => c.name ?? '-'),
      );
      await change(id, 1200, null);
      await CsvStore(db).importOwn(file);
      final s = await month();
      expect((s.spent, s.lent, s.left), (1200, 0, 58800));
      expect(await store.all(), isEmpty);
      // Nor does it keep a name that nobody can see.
      await add(DebtMoveKind.lent, 5);
      await store.rename((await store.all()).single.person.id, 'Anu');

      // What is gone with its expense comes back with it.
      await ledger.deleteEntry(id);
      await CsvStore(db).importOwn(file);
      final again = await month();
      expect((again.spent, again.lent), (600, 605));
    });

    test('counts in the month it is from, whatever day months start', () async {
      for (final start in [
        const StartDay(25),
        const StartDay(28),
        StartDay.last,
      ]) {
        final months = MonthCalendar(start);
        final feb = months.containing(Day(2028, 2, 10));
        final next = months.after(feb);
        Future<MonthSummary> of(Period period) async =>
            (await ledger.month(period, months)).summary(today);
        final before = (await of(feb)).left + (await of(next)).left;
        final parts = const IPaid(['Anu', 'Ravi']).of(1001)!;
        final id = await ledger.addEntry(
          amount: parts.own,
          day: feb.lastDay,
          calendar: months,
          categoryId: 'builtin-eatingOut',
          owed: parts.owed,
        );
        final people = await store.all();
        for (final view in people) {
          await store.settle(view.person.id, day: next.start, calendar: months);
        }
        final (own, back) = (await of(feb), await of(next));
        final reason = 'months on ${start.day}';
        expect((own.spent, own.lent), (334, 667), reason: reason);
        expect((back.spent, back.lent), (0, -667), reason: reason);
        expect(back.extraIncome, 0);
        expect(own.left + back.left, before - 334, reason: reason);

        // Paid back already, so what is gone with the expense is owed to them.
        final removed = await ledger.deleteEntry(id);
        expect((await of(feb)).lent, 0);
        expect((await balances()).values, unorderedEquals([-334, -333]));
        await ledger.restoreEntries(removed);
        expect((await balances()).values, [0, 0]);
        await db.customStatement('DELETE FROM debt_moves');
        await db.customStatement('DELETE FROM entries');
        await db.customStatement('DELETE FROM budget_months');
      }
    });

    test('a long row of changes always adds up', () async {
      final random = Random(3);
      const names = ['Anu', 'Ravi', 'Sam', 'Zoe'];
      final removed = <List<String>>[];
      final live = <String, SplitParts>{};
      final gone = <SplitParts>[];
      for (var i = 0; i < 120; i++) {
        final friends = ([
          ...names,
        ]..shuffle(random)).take(1 + random.nextInt(4));
        final split = random.nextInt(4) == 0
            ? SomeonePaid(friends.first)
            : IPaid([...friends]);
        final typed = 50 + random.nextInt(5000);
        switch (random.nextInt(4)) {
          case 0 || 1:
            live[await spend(typed, split)] = split.of(typed)!;
          case 2 when live.isNotEmpty:
            final id = live.keys.elementAt(random.nextInt(live.length));
            await change(id, typed, split);
            live[id] = split.of(typed)!;
          case 3 when live.isNotEmpty:
            final id = live.keys.elementAt(random.nextInt(live.length));
            removed.add(await ledger.deleteEntry(id));
            gone.add(live.remove(id)!);
            if (random.nextBool()) {
              final ids = removed.removeLast();
              await ledger.restoreEntries(ids);
              live[ids.single] = gone.removeLast();
            }
          case _:
        }
        var own = 0;
        var lent = 0;
        final open = <String, int>{};
        for (final parts in live.values) {
          own += parts.own;
          lent += parts.lent;
          for (final (:name, :kind, :amount) in parts.owed) {
            final charge = kind == DebtMoveKind.lent ? amount : -amount;
            open[name] = (open[name] ?? 0) + charge;
          }
        }
        final s = await month();
        expect((s.spent, s.lent), (own, lent), reason: 'step $i');
        expect(s.left, 60000 - own - lent);
        final shown = await balances();
        for (final MapEntry(:key, :value) in open.entries) {
          expect(shown[key] ?? 0, value, reason: 'step $i, $key');
        }
      }
      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    });
  });

  test('Activity lists all of it and finds it by name and note', () async {
    final activity = ActivityStore(db);
    await add(DebtMoveKind.lent, 70, name: 'Zoe', counts: false, note: 'Taxi');
    final id = await spend(1200, const IPaid(['Anu', 'Ravi']));
    Future<List<String>> find(String text) async => [
      for (final row in (await activity.find(
        ActivitySearch([SearchWord(text: text)]),
        calendar: calendar,
        today: today,
        limit: 9,
      )).rows)
        '${row.kind.name} ${row.text} ${row.amount}',
    ];
    expect(await find('ravi'), ['lent Ravi 400']);
    expect(await find('dinner'), [
      'lent Ravi 400',
      'lent Anu 400',
      'expense Dinner 400',
    ]);
    expect(await find('taxi'), ['lent Zoe 70']);
    final rows = await activity.latest(9);
    expect(rows, hasLength(4));
    final share = rows.firstWhere((r) => r.text == 'Ravi');
    expect((share.expenseId, share.note, share.isShare), (id, 'Dinner', false));
    expect(rows.firstWhere((r) => r.id == id).isShare, isTrue);
    expect(rows.firstWhere((r) => r.text == 'Zoe').isFromBefore, isTrue);
    // The last time it was bought is never a share.
    final found = await activity.find(
      const ActivitySearch([SearchWord(text: 'dinner')]),
      calendar: calendar,
      today: today,
      limit: 1,
    );
    expect(found.lastTime!.id, id);
    // Adding it again fills in what it cost the user.
    expect((await activity.toAddAgain(id))!.amount, 400);
  });

  test('suggestions know a share, also one that was made later', () async {
    final history = HistoryStore(db);
    final id = await spend(1200, null);
    expect((await history.load()).newestFirst.single.isSplit, isFalse);
    await Future<void>.delayed(const Duration(milliseconds: 3));
    await change(id, 1200, const IPaid(['Anu']));
    final seen = (await history.load()).newestFirst.single;
    expect((seen.isSplit, seen.amount), (true, 600));
  });

  test('open pages follow', () async {
    final seen = <int>[];
    final looking = store.watch().listen(
      (people) => seen.add(balanceOfAll(people)),
    );
    addTearDown(looking.cancel);
    await settleStreams();
    final id = await spend(1200, const IPaid(['Anu', 'Ravi']));
    await settleStreams();
    await ledger.deleteEntry(id);
    await settleStreams();
    expect(seen, [0, 800, 0]);
  });

  test(
    'Undo of a new split bill leaves the list of people as it was',
    () async {
      final cal = MonthCalendar(const StartDay(1));
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final debts = DebtStore(db);
      final day = Day(2027, 4, 3);
      await debts.add(
        name: 'Ravi',
        kind: DebtMoveKind.lent,
        amount: 300,
        day: day,
        calendar: cal,
      );
      final ravi = (await debts.all()).single.person.id;
      await debts.settle(ravi, day: day, calendar: cal);
      await debts.removePerson(ravi);
      expect(await debts.all(), isEmpty);
      await Future<void>.delayed(const Duration(milliseconds: 5));
      final id = await LedgerStore(db).addEntry(
        amount: 100,
        day: day,
        calendar: cal,
        categoryId: 'builtin-home',
        owed: [(name: 'Ravi', kind: DebtMoveKind.lent, amount: 100)],
      );
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await LedgerStore(db).deleteEntry(id);
      expect(await debts.all(), isEmpty);
    },
  );
}

int balanceOfAll(List<PersonView> people) =>
    people.fold(0, (sum, view) => sum + view.balance);
