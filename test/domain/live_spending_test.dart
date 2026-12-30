import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/live_spending.dart';
import 'package:spendlight/domain/models.dart';

void main() {
  final today = Day(2027, 4, 12);
  const goa = LiveOccasion(id: 7, occasionId: 'goa');

  LiveState? trip({
    int start = 0,
    int? end,
    bool isDone = false,
    int spent = 125000,
    int? budget = 300000,
  }) => LiveState.occasion(
    goa,
    name: 'Goa trip',
    kind: OccasionKind.trip,
    start: today.addDays(start),
    end: end == null ? null : today.addDays(end),
    isDone: isDone,
    spent: spent,
    budget: budget,
    today: today,
  );

  test('an occasion is kept in view while it is going on, or almost', () {
    bool may(int start, [int? end]) => mayKeepInView(
      start: today.addDays(start),
      end: end == null ? null : today.addDays(end),
      isDone: false,
      today: today,
    );
    expect(
      [may(0), may(-3, 0), may(-3, 4), may(1), may(2, 9)],
      [for (var i = 0; i < 5; i++) true],
    );
    // Never for days until something that is far away, nor for what is over.
    expect(
      [may(3), may(180), may(-1), may(-3, -1)],
      [for (var i = 0; i < 4; i++) false],
    );
    expect(trip(isDone: true), isNull);
    expect(trip(start: 9), isNull);
  });

  test('it ends with the last day', () {
    expect(trip()!.until, today);
    expect(trip(end: 4)!.until, today.addDays(4));
    // An end before the start is none.
    expect(trip(end: -4)!.until, today);
    expect(trip()!.hasBegun, isTrue);
    expect(trip(start: 1)!.hasBegun, isFalse);
  });

  test('the bar says how much of the budget is spent', () {
    expect(trip()!.done, 416);
    expect(trip(spent: 0)!.done, 0);
    // More came back than was spent.
    expect(trip(spent: -500)!.done, 0);
    expect(trip(spent: 300000)!.done, 1000);
    expect(trip(spent: 900000)!.done, 1000);
    expect(trip(spent: 299999)!.done, 999);
    expect(trip(budget: null)!.done, isNull);
    expect(trip(budget: 0)!.done, isNull);
  });

  test('a full bar says where the budget ended', () {
    expect(
      (trip()!.left, trip()!.isOver, trip()!.limit),
      (175000, false, null),
    );
    final spentAll = trip(spent: 300000)!;
    expect((spentAll.left, spentAll.isOver, spentAll.limit), (0, false, null));
    final over = trip(spent: 400000)!;
    expect((over.left, over.isOver, over.limit), (-100000, true, 750));
    // There is always something to see of both.
    expect(trip(spent: 300001)!.limit, 999);
    expect(trip(spent: 900000000, budget: 100)!.limit, 1);
    for (final budget in [null, 0]) {
      final none = trip(budget: budget)!;
      expect((none.left, none.isOver, none.limit), (null, false, null));
    }
  });

  test('nothing is named unless the user wants that', () {
    const details = (
      latest: [
        (
          name: 'Taxi',
          categoryName: null,
          builtIn: null,
          icon: null,
          amount: 5,
        ),
      ],
      next: null,
    );
    LiveState of(LiveOccasion choice) => LiveState.occasion(
      choice,
      name: 'Goa trip',
      kind: OccasionKind.trip,
      start: today,
      end: null,
      isDone: false,
      spent: 5,
      budget: null,
      today: today,
      details: details,
    )!;
    expect(of(goa).details, noLiveDetails);
    expect(of(goa.changed(hasDetails: true)).details, details);
  });

  test('shopping is over with its day', () {
    final shopping = LiveShopping(id: 3, limit: 200000, day: today);
    final state = LiveState.shopping(shopping, spent: 50000, today: today)!;
    expect((state.name, state.budget, state.done), (null, 200000, 250));
    expect(state.until, today);
    for (final day in [today.addDays(1), today.addDays(-1)]) {
      expect(LiveState.shopping(shopping, spent: 0, today: day), isNull);
    }
  });

  test('what is stored comes back, and what is damaged is nothing', () {
    for (final choice in [
      goa,
      goa.changed(isOnLockScreen: true),
      goa.changed(hasDetails: true),
      LiveShopping(
        id: 3,
        limit: 200000,
        day: today,
        isOnLockScreen: true,
      ).changed(hasDetails: true),
    ]) {
      final read = LiveChoice.fromStored(choice.toStored())!;
      expect(read.runtimeType, choice.runtimeType);
      expect(read.toStored(), choice.toStored());
    }
    // Only a clear yes is one.
    expect((goa.isOnLockScreen, goa.hasDetails), (false, false));
    // As it was stored before there was such a question.
    expect(
      LiveChoice.fromStored({'id': 1, 'occasion': 'a', 'lock': true})!
          .hasDetails,
      isFalse,
    );
    expect(
      LiveChoice.fromStored({'id': 1, 'occasion': 'a', 'lock': 'yes'})!
          .isOnLockScreen,
      isFalse,
    );
    for (final stored in [
      null,
      'goa',
      const <String, Object?>{},
      {'occasion': 'goa'},
      {'id': 1},
      {'id': 1, 'limit': 0, 'day': '2027-04-12'},
      {'id': 1, 'limit': 5, 'day': 'soon'},
    ]) {
      expect(LiveChoice.fromStored(stored), isNull, reason: '$stored');
    }
  });
}
