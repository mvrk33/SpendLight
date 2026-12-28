import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/debts.dart';
import 'package:spendlight/domain/models.dart';

DebtMove move(DebtMoveKind kind, int amount) =>
    DebtMove(kind: kind, amount: amount, day: Day(2027, 4, 1));

void main() {
  const lent = DebtMoveKind.lent;
  const gotBack = DebtMoveKind.gotBack;
  const borrowed = DebtMoveKind.borrowed;
  const paidBack = DebtMoveKind.paidBack;

  test('the balance says who owes whom', () {
    expect(balanceOf([]), 0);
    expect(balanceOf([move(lent, 500)]), 500);
    expect(balanceOf([move(lent, 500), move(gotBack, 200)]), 300);
    expect(balanceOf([move(borrowed, 500), move(paidBack, 100)]), -400);
    // More came back than was lent.
    expect(balanceOf([move(lent, 500), move(gotBack, 600)]), -100);
  });

  test('settling closes a balance exactly', () {
    expect(settling(0), isNull);
    for (final balance in [500, -1, 7]) {
      final rest = settling(balance)!;
      expect(balance + move(rest.kind, rest.amount).charge, 0);
    }
  });

  test('what one owes is never taken off what another gets', () {
    final totals = DebtTotals.of([500, -300, 0, 20]);
    expect((totals.toGetBack, totals.toPayBack, totals.count), (520, 300, 3));
    expect(DebtTotals.of([0, 0]).isOpen, isFalse);
  });

  test('a reason is only given when one thing explains everything', () {
    ({DebtMove move, String note}) happened(
      DebtMoveKind kind,
      int amount, [
      String note = '',
    ]) => (move: move(kind, amount), note: note);
    expect(reasonFor(300, [happened(lent, 300, ' Dinner ')]), 'Dinner');
    expect(reasonFor(300, [happened(lent, 300)]), isNull);
    expect(
      reasonFor(500, [
        happened(lent, 300, 'Dinner'),
        happened(lent, 200, 'Taxi'),
      ]),
      isNull,
    );
    // What was settled before does not matter.
    expect(
      reasonFor(300, [
        happened(lent, 300, 'Dinner'),
        happened(gotBack, 200),
        happened(lent, 200, 'Taxi'),
      ]),
      'Dinner',
    );
    expect(reasonFor(0, []), isNull);
  });

  test('names are the same whatever their spaces and capitals', () {
    expect(tidyName('  Ravi   Kumar '), 'Ravi Kumar');
    expect(nameKey('RAVI  kumar'), nameKey('Ravi Kumar '));
    expect(nameKey('Ravi'), isNot(nameKey('Ravi 2')));
    expect(nameKey('रवि '), 'रवि');
  });

  test('equal parts always add up, and differ by one at most', () {
    expect(splitEqually(120000, 4), [30000, 30000, 30000, 30000]);
    expect(splitEqually(10000, 3), [3334, 3333, 3333]);
    expect(splitEqually(0, 2), [0, 0]);
    final random = Random(5);
    for (var i = 0; i < 500; i++) {
      final amount = random.nextInt(1 << 32);
      final parts = splitEqually(amount, 1 + random.nextInt(30));
      expect(parts.fold(0, (a, b) => a + b), amount);
      expect(parts.reduce(max) - parts.reduce(min), lessThanOrEqualTo(1));
    }
  });

  group('a split', () {
    test('that the user paid lends the parts of the others', () {
      final parts = const IPaid(['Anu', 'Ravi', 'Sam']).of(120000)!;
      expect((parts.own, parts.lent, parts.typed), (30000, 90000, 120000));
      expect(parts.owed.first, (name: 'Anu', kind: lent, amount: 30000));
    });

    test('with own amounts leaves the rest to the user', () {
      const split = IPaid(['Anu', 'Ravi'], amounts: [500, 200]);
      expect(split.of(1000)!.own, 300);
      expect(split.of(1100)!.own, 400);
      expect(split.of(701)!.own, 1);
      // Nothing would be left, so it is not an expense any more.
      expect(split.of(700), isNull);
      expect(split.of(100), isNull);
      expect(const IPaid(['Anu'], amounts: [0]).of(100), isNull);
    });

    test('that somebody else paid borrows the own share', () {
      final parts = const SomeonePaid('Ravi').of(300)!;
      expect((parts.own, parts.lent, parts.typed), (300, -300, 300));
      expect(parts.owed.single, (name: 'Ravi', kind: borrowed, amount: 300));
      expect(const SomeonePaid('Ravi').of(0), isNull);
    });

    test('too small for everybody is none', () {
      expect(const IPaid(['Anu', 'Ravi']).of(2), isNull);
      expect(const IPaid(['Anu', 'Ravi']).of(3)!.own, 1);
      expect(const IPaid([]).of(300), isNull);
    });

    test('is found again in what was saved, for any amount', () {
      for (final split in const [
        IPaid(['Anu']),
        IPaid(['Anu', 'Ravi', 'Sam']),
        IPaid(['Anu', 'Ravi'], amounts: [500, 200]),
        SomeonePaid('Ravi'),
      ]) {
        for (final typed in [1000, 1001, 1003, 99999]) {
          final parts = split.of(typed)!;
          final found = BillSplit.fromSaved(parts.own, parts.owed)!;
          expect(found.runtimeType, split.runtimeType);
          expect(found.of(parts.typed)!.own, parts.own);
          expect(found.of(parts.typed)!.owed, parts.owed);
          if (split is IPaid && split.amounts == null) {
            expect((found as IPaid).amounts, isNull);
          }
        }
      }
      expect(BillSplit.fromSaved(300, []), isNull);
    });

    test('survives a draft, and damage in one', () {
      for (final split in const [
        IPaid(['Anu', 'Ravi']),
        IPaid(['Anu', 'Ravi'], amounts: [500, 200]),
        SomeonePaid('Ravi'),
      ]) {
        final again = BillSplit.fromJson(split.toJson())!;
        expect(again.of(1000)!.owed, split.of(1000)!.owed);
      }
      for (final broken in [
        null,
        3,
        {'with': 'Anu'},
        {
          'with': ['Anu'],
          'amounts': <int>[],
        },
        {
          'with': ['Anu', 4],
          'amounts': [5, 6],
        },
      ]) {
        expect(BillSplit.fromJson(broken), isNull);
      }
    });
  });
}
