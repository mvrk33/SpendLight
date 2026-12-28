import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/month_rules.dart';

final sampleApril = Period(Day(2027, 4, 1), Day(2027, 5, 1));

/// April 2027 as in the design: of a salary of 60,000 there are 23,410.50 left
/// on the 12th. The last 90 of [spent] are from [today].
MonthSummary sampleMonth({
  int? salary = 6000000,
  int fixed = 3200000,
  int goals = 0,
  int spent = 458950,
  int lent = 0,
  Day? today,
}) {
  final day = today ?? Day(2027, 4, 12);
  Entry expense(int amount, Day day) =>
      Entry(id: '$day', kind: EntryKind.expense, amount: amount, day: day);
  return MonthSummary.of(
    MonthInput(
      period: sampleApril,
      salary: salary,
      fixed: [FixedItem(id: 'rent', name: 'Rent', planned: fixed)],
      goalMoves: [
        if (goals > 0) GoalMove(kind: GoalMoveKind.setAside, amount: goals),
      ],
      debtMoves: [
        if (lent != 0)
          DebtMove(
            kind: lent > 0 ? DebtMoveKind.lent : DebtMoveKind.borrowed,
            amount: lent.abs(),
            day: day,
          ),
      ],
      entries: [
        if (spent > 9000) expense(spent - 9000, sampleApril.start),
        if (spent > 0) expense(9000, day),
      ],
    ),
    today: day,
  );
}
