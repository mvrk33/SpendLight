import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/debt_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/data/stores/tick_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/quick_entry.dart';

import '../app/pump_app.dart';

/// What was ticked off on a widget counts exactly once.
void main() {
  late AppDatabase db;
  late LedgerStore ledger;
  late DebtStore debts;
  late TickStore ticks;
  final calendar = MonthCalendar(const StartDay(1));
  final april = calendar.containing(testToday);
  final at = DateTime(2027, 4, 12, 10).millisecondsSinceEpoch;

  setUp(() {
    db = memoryDatabase();
    ledger = LedgerStore(db);
    debts = DebtStore(db);
    ticks = TickStore(db);
  });
  tearDown(() => db.close());

  HomeTick tick(
    String id,
    TickKind kind,
    String about, {
    int amount = 50000,
    int? moment,
  }) => HomeTick(
    id: id,
    kind: kind,
    about: about,
    amount: amount,
    day: testToday,
    at: moment ?? at,
  );

  Future<String> rent() => ledger.addFixed(
    period: april,
    calendar: calendar,
    name: 'Rent',
    planned: 50000,
    categoryId: 'builtin-home',
    dueDay: 5,
  );

  Future<String> lend(int amount) async {
    await debts.add(
      name: 'Ravi',
      kind: DebtMoveKind.lent,
      amount: amount,
      day: testToday,
      calendar: calendar,
    );
    return (await debts.all()).single.person.id;
  }

  Future<int> balance() async => (await debts.all()).single.balance;

  group('a bill', () {
    test('is paid at the moment of the tap, once', () async {
      final id = await rent();
      final paid = tick('one', TickKind.paid, id);
      expect((await ticks.save(paid))!.name, 'Rent');
      var bill = (await ledger.fixedItem(id))!;
      expect((bill.status, bill.paidAt), (FixedStatus.paid, at));
      expect(await ticks.watchLast().first, 'one');
      // The phone stopped the app before it could say that it was done, and the
      // user has opened the bill again meanwhile.
      await ledger.markOpen(id);
      expect(await ticks.save(paid), isNull);
      bill = (await ledger.fixedItem(id))!;
      expect(bill.status, FixedStatus.open);
    });

    test('that was ticked in the app meanwhile stays as it is', () async {
      final id = await rent();
      await ledger.markPaid(id, actual: 60000, paidAt: at - 1000);
      expect(await ticks.save(tick('one', TickKind.paid, id)), isNull);
      final bill = (await ledger.fixedItem(id))!;
      expect((bill.actual, bill.paidAt), (60000, at - 1000));
      // Nothing was done, so there is nothing to take back.
      expect(await ticks.undo('one'), isTrue);
      expect((await ledger.fixedItem(id))!.status, FixedStatus.paid);
    });

    test('is open again after Undo, and can be paid again', () async {
      final id = await rent();
      await ticks.save(tick('one', TickKind.paid, id));
      expect(await ticks.undo('one'), isTrue);
      expect((await ledger.fixedItem(id))!.status, FixedStatus.open);
      expect(await ticks.save(tick('two', TickKind.paid, id)), isNotNull);
      expect((await ledger.fixedItem(id))!.status, FixedStatus.paid);
    });

    test('that is gone changes nothing', () async {
      expect(await ticks.save(tick('one', TickKind.paid, 'gone')), isNull);
      expect(await ticks.undo('something else'), isFalse);
    });
  });

  group('money that came back', () {
    test('settles once', () async {
      final ravi = await lend(50000);
      final got = tick('one', TickKind.gotBack, ravi);
      expect((await ticks.save(got))!.name, 'Ravi');
      expect(await balance(), 0);
      expect(await ticks.save(got), isNull);
      expect(await balance(), 0);
      final move = (await debts.move('one'))!;
      expect((move.day, move.createdAt), (testToday, at));
    });

    test('is what the widget said, and never more than is open', () async {
      final ravi = await lend(50000);
      // More was lent after the widget was drawn.
      await lend(20000);
      await ticks.save(tick('one', TickKind.gotBack, ravi));
      expect(await balance(), 20000);
      // Most of it was entered in the app already.
      await ticks.save(tick('two', TickKind.gotBack, ravi, amount: 70000));
      expect(await balance(), 0);
      expect(await ticks.save(tick('three', TickKind.gotBack, ravi)), isNull);
    });

    test('never turns around who owes whom', () async {
      final ravi = await lend(50000);
      expect(await ticks.save(tick('one', TickKind.paidBack, ravi)), isNull);
      expect(await balance(), 50000);
    });

    test(
      'is known by its ID, also after a restore has emptied the rest',
      () async {
        final ravi = await lend(50000);
        final got = tick('one', TickKind.gotBack, ravi);
        await ticks.save(got);
        await ticks.undo('one');
        await SettingsStore(db).setHomeTicks(const []);
        expect(await ticks.save(got), isNull);
        expect(await balance(), 50000);
      },
    );

    test('is taken back with Undo', () async {
      final ravi = await lend(50000);
      await ticks.save(tick('one', TickKind.gotBack, ravi));
      await ticks.undo('one');
      expect(await balance(), 50000);
      // It may come a second time.
      await ticks.undo('one');
      expect(await balance(), 50000);
    });
  });

  test('only the latest ones are remembered', () async {
    for (var i = 0; i < 120; i++) {
      await ticks.save(tick('$i', TickKind.paid, 'gone'));
    }
    expect(await ticks.undo('0'), isFalse);
    expect(await ticks.undo('119'), isTrue);
    expect(await ticks.watchLast().first, '119');
  });
}
