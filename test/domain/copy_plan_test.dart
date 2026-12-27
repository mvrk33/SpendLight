import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/copy_plan.dart';

const startDay = StartDay(1);
final february = Period.startingIn(2027, 2, startDay);

CopySource bill(
  String id, {
  int planned = 1000,
  int? actual,
  int? dueDay = 5,
  String? lastMonth,
}) => CopySource(
  seriesId: id,
  name: id,
  planned: planned,
  actual: actual,
  categoryId: 'c',
  dueDay: dueDay,
  lastMonth: lastMonth,
);

CopyPlan plan(
  List<CopySource> from, {
  Period? to,
  StartDay start = startDay,
  Set<String> existing = const {},
}) => CopyPlan.of(
  from: from,
  to: to ?? february,
  startDay: start,
  existing: existing,
);

void main() {
  test('copying again finds nothing left to add', () {
    final from = [bill('rent'), bill('phone'), bill('gym')];
    final first = plan(from);
    expect(first.ready, hasLength(3));
    final again = plan(
      from,
      existing: {for (final row in first.ready) row.source.seriesId},
    );
    expect(again.ready, isEmpty);
    expect(again.rows.map((r) => r.state).toSet(), {CopyState.alreadyAdded});
  });

  test('a bill that was in the source month twice is offered once', () {
    final result = plan([bill('rent'), bill('rent'), bill('phone')]);
    expect(result.rows, hasLength(2));
    expect(result.rows.first.dueDates, hasLength(1));
  });

  test('a bill due on the 31st moves to the end of a short month', () {
    final row = plan([bill('rent', dueDay: 31)]).rows.single;
    expect(row.dueDates, [Day(2027, 2, 28)]);
    final march = plan([
      bill('rent', dueDay: 31),
    ], to: Period.startingIn(2027, 3, startDay)).rows.single;
    expect(march.dueDates, [Day(2027, 3, 31)]);
  });

  test('a bill without a due day is still copied once', () {
    expect(plan([bill('x', dueDay: null)]).rows.single.dueDates, [null]);
  });

  test('a loan is copied up to its last month, then frees its money', () {
    final loan = bill('loan', planned: 7000, lastMonth: '2027-02');
    expect(plan([loan]).rows.single.state, CopyState.ready);
    final march = plan([
      loan,
      bill('rent'),
    ], to: Period.startingIn(2027, 3, startDay));
    expect(march.ready.single.source.seriesId, 'rent');
    expect(march.freed, 7000);
  });

  test('a different paid amount is offered, never applied', () {
    final row = plan([bill('power', planned: 1500, actual: 1840)]).rows.single;
    expect(row.source.planned, 1500);
    expect(row.differentActual, 1840);
    expect(plan([bill('a', actual: 1000)]).rows.single.differentActual, isNull);
    expect(plan([bill('a')]).rows.single.differentActual, isNull);
  });

  test('a longer month after a start day change can hold a bill twice', () {
    final long = Period(Day(2027, 2, 1), Day(2027, 3, 25));
    final row = plan(
      [bill('rent')],
      to: long,
      start: const StartDay(25),
    ).rows.single;
    expect(row.dueDates, [Day(2027, 2, 5), Day(2027, 3, 5)]);
  });
}
