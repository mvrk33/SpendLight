// Drift reads these getters as descriptions, and CHECK rules name themselves.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

import '../../domain/calendar.dart';
import '../../domain/models.dart';

class DayConverter extends TypeConverter<Day, String> {
  const DayConverter();

  @override
  Day fromSql(String fromDb) => Day.parse(fromDb);

  @override
  String toSql(Day value) => value.toString();
}

/// When a row was made, changed and removed, in UTC milliseconds. Removed rows
/// stay for Undo and are forgotten after a while. See `forgetRemoved`.
mixin Tracked on Table {
  IntColumn get createdAt => integer().clientDefault(nowMillis)();
  IntColumn get updatedAt => integer().clientDefault(nowMillis)();
  IntColumn get deletedAt => integer().nullable()();

  @override
  bool get isStrict => true;
}

int nowMillis() => DateTime.now().millisecondsSinceEpoch;

/// App preferences. Values are JSON, so a new preference needs no migration.
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};

  @override
  bool get isStrict => true;
}

@DataClassName('CategoryRow')
class Categories extends Table with Tracked {
  TextColumn get id => text()();

  /// Null for a built-in category that still uses its translated name.
  TextColumn get name => text().nullable()();

  /// Names the translation and the icon of a built-in category.
  TextColumn get builtIn => text().nullable()();

  /// Names the icon when it differs from the built-in one.
  TextColumn get icon => text().nullable()();
  TextColumn get bucket => textEnum<Bucket>()();
  IntColumn get sortOrder => integer()();
  IntColumn get archivedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Made when something is first saved in a month. Looking at a month never
/// makes one.
@DataClassName('MonthRow')
class BudgetMonths extends Table with Tracked {
  /// `YYYY-MM` of the first day.
  TextColumn get id => text()();
  TextColumn get startDay => text().map(const DayConverter())();

  /// The first day of the next month, so not part of this one.
  TextColumn get endDay => text().map(const DayConverter())();

  /// Set when the salary differs in this month only.
  IntColumn get salaryOverride => integer().nullable()();
  TextColumn get salaryState =>
      textEnum<SalaryState>().withDefault(const Constant('expected'))();

  /// When the salary was marked as received, in UTC milliseconds.
  IntColumn get salaryReceivedAt => integer().nullable()();

  /// Set once the user has copied last month's list or chosen to start empty.
  BoolColumn get isSetUp => boolean().withDefault(const Constant(false))();

  /// Brought over from the month before. Negative after an overspend.
  IntColumn get carryIn => integer().withDefault(const Constant(0))();

  /// What the month before had left when the user decided about it. Null while
  /// undecided. A different figure now means that month was changed later.
  IntColumn get carryDecidedOn => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Somebody in the family, whom money can be spent for. It only groups expenses
/// and bills, and never changes what is left.
@DataClassName('MemberRow')
class Members extends Table with Tracked {
  TextColumn get id => text()();
  TextColumn get name => text()();

  /// The number of the colour behind the first letter.
  IntColumn get colour => integer()();
  IntColumn get sortOrder => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The salary from a month onward, so that a raise never changes the past.
@DataClassName('SalaryRateRow')
class SalaryRates extends Table with Tracked {
  TextColumn get fromMonth => text()();
  IntColumn get amount => integer().check(amount.isBiggerOrEqualValue(0))();

  @override
  Set<Column<Object>> get primaryKey => {fromMonth};
}

/// What a fixed expense is, across months.
@DataClassName('FixedSeriesRow')
class FixedSeries extends Table with Tracked {
  TextColumn get id => text()();

  /// 1 to 31. Kept as chosen, so the 31st returns after a short month.
  IntColumn get dueDay =>
      integer().nullable().check(dueDay.isBetweenValues(1, 31))();

  /// Nothing is due after this day, for loans that end. A date rather than a
  /// month, so that changing the start day cannot move it.
  TextColumn get lastDay => text().map(const DayConverter()).nullable()();
  TextColumn get reminder =>
      textEnum<BillReminder>().withDefault(const Constant('toPay'))();

  /// How often it comes: every [every] months or weeks. See `BillRhythm`.
  TextColumn get repeat =>
      textEnum<BillRepeat>().withDefault(const Constant('month'))();
  IntColumn get every => integer()
      .withDefault(const Constant(1))
      .check(every.isBetweenValues(1, 12))();

  /// The day all others are counted from. Null for an ordinary monthly bill.
  TextColumn get firstDue => text().map(const DayConverter()).nullable()();

  /// Whom it is for. Null for everyone.
  TextColumn get memberId => text().nullable().references(Members, #id)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A fixed expense in one month, with its own name and amounts, so editing one
/// month never changes another. It holds its own payment, so the payment cannot
/// be counted anywhere else.
@DataClassName('FixedItemRow')
@TableIndex.sql(
  'CREATE INDEX fixed_items_by_goal ON fixed_items (goal_id) '
  'WHERE goal_id IS NOT NULL',
)
class FixedItems extends Table with Tracked {
  TextColumn get id => text()();
  TextColumn get monthId => text().references(BudgetMonths, #id)();
  TextColumn get seriesId => text().references(FixedSeries, #id)();

  /// A bill can fall twice in a long month.
  IntColumn get occurrence => integer().withDefault(const Constant(1))();
  TextColumn get name => text()();
  TextColumn get categoryId => text().references(Categories, #id)();
  IntColumn get planned => integer().check(planned.isBiggerOrEqualValue(0))();
  IntColumn get actual =>
      integer().nullable().check(actual.isBiggerOrEqualValue(0))();
  TextColumn get status =>
      textEnum<FixedStatus>().withDefault(const Constant('open'))();
  TextColumn get dueDate => text().map(const DayConverter()).nullable()();

  /// When it was marked as paid, in UTC milliseconds.
  IntColumn get paidAt => integer().nullable()();

  /// The goal that pays for it, and how much. That money left the month when
  /// it was set aside, so it is not taken out again.
  TextColumn get goalId => text().nullable().references(Goals, #id)();
  IntColumn get fromGoal => integer()
      .withDefault(const Constant(0))
      .check(fromGoal.isBiggerOrEqualValue(0))();

  /// The bulk copy that added it, so that the copy can be undone as one.
  TextColumn get batchId => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  /// Makes a duplicate copy impossible.
  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {monthId, seriesId, occurrence},
  ];
}

@DataClassName('EntryRow')
@TableIndex(name: 'entries_by_month', columns: {#monthId, #day})
@TableIndex.sql(
  'CREATE INDEX entries_by_goal ON entries (goal_id) '
  'WHERE goal_id IS NOT NULL',
)
@TableIndex.sql(
  'CREATE INDEX entries_by_expense ON entries (refers_to) '
  'WHERE refers_to IS NOT NULL',
)
@TableIndex.sql(
  'CREATE INDEX entries_by_loan ON entries (loan_id) '
  'WHERE loan_id IS NOT NULL',
)
@TableIndex.sql(
  'CREATE INDEX entries_by_occasion ON entries (occasion_id) '
  'WHERE occasion_id IS NOT NULL',
)
class Entries extends Table with Tracked {
  TextColumn get id => text()();
  TextColumn get monthId => text().references(BudgetMonths, #id)();
  TextColumn get kind => textEnum<EntryKind>()();
  IntColumn get amount => integer().check(amount.isBiggerThanValue(0))();
  TextColumn get day => text().map(const DayConverter())();
  TextColumn get categoryId => text().nullable().references(Categories, #id)();
  TextColumn get note => text().withDefault(const Constant(''))();

  /// For money back, the expense it belongs to.
  TextColumn get refersTo => text().nullable().references(Entries, #id)();

  /// The goal that paid for it, and how much. For money back, the part that
  /// returns to the goal.
  TextColumn get goalId => text().nullable().references(Goals, #id)();
  IntColumn get fromGoal => integer()
      .withDefault(const Constant(0))
      .check(fromGoal.isBiggerOrEqualValue(0))();

  /// The import that added it, so that the import can be undone as one.
  TextColumn get batchId => text().nullable()();

  /// The loan this is an extra payment for.
  TextColumn get loanId => text().nullable().references(Loans, #id)();

  /// The occasion it was for, and which of its costs. They only group expenses
  /// and never change what is left.
  TextColumn get occasionId => text().nullable().references(Occasions, #id)();
  TextColumn get occasionItemId =>
      text().nullable().references(OccasionItems, #id)();

  /// Whom it was for. Null for everyone.
  TextColumn get memberId => text().nullable().references(Members, #id)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// What the user really had at one moment. The missing or extra amount is worked
/// out from the records and never stored.
@DataClassName('BalanceCheckRow')
class BalanceChecks extends Table with Tracked {
  TextColumn get id => text()();
  TextColumn get monthId => text().references(BudgetMonths, #id)();
  TextColumn get day => text().map(const DayConverter())();
  IntColumn get checkedAt => integer()();
  IntColumn get inHand => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Something to save for. How much is in it is always worked out from the moves
/// and purchases.
class Goals extends Table with Tracked {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get type => textEnum<GoalType>()();
  IntColumn get target => integer().check(target.isBiggerThanValue(0))();

  /// Saved before the goal was made. It belongs to no month.
  IntColumn get opening => integer()
      .withDefault(const Constant(0))
      .check(opening.isBiggerOrEqualValue(0))();

  /// When the money is needed. A goal can have a date, a monthly amount, both or
  /// neither. With both, [monthly] is the least it gets.
  TextColumn get date => text().map(const DayConverter()).nullable()();

  /// The day of the month [date] was first set to. A repeat due on the 31st
  /// must not stay on the 28th after February.
  IntColumn get dueDay => integer().nullable()();
  IntColumn get monthly =>
      integer().nullable().check(monthly.isBiggerThanValue(0))();

  /// Most important first.
  IntColumn get rank => integer()();

  /// For costs that come again, such as insurance every 12 months.
  IntColumn get repeatMonths => integer().nullable()();
  TextColumn get state =>
      textEnum<GoalState>().withDefault(const Constant('active'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('GoalMoveRow')
@TableIndex(name: 'goal_moves_by_goal', columns: {#goalId})
class GoalMoves extends Table with Tracked {
  TextColumn get id => text()();
  TextColumn get goalId => text().references(Goals, #id)();
  TextColumn get monthId => text().references(BudgetMonths, #id)();
  TextColumn get kind => textEnum<GoalMoveKind>()();
  IntColumn get amount => integer().check(amount.isBiggerThanValue(0))();
  TextColumn get day => text().map(const DayConverter())();

  /// Moves that were made together, so that they can be undone as one.
  TextColumn get batchId => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The monthly amount for goals from a month onward. It is also the savings
/// part of the budget: one number, changed in either place.
@DataClassName('GoalAmountRow')
class GoalAmounts extends Table with Tracked {
  TextColumn get fromMonth => text()();
  IntColumn get amount => integer().check(amount.isBiggerOrEqualValue(0))();

  @override
  Set<Column<Object>> get primaryKey => {fromMonth};
}

/// Limits from a month onward. They warn, and never change what is left.
@DataClassName('LimitRow')
class Limits extends Table with Tracked {
  TextColumn get fromMonth => text()();

  /// `need`, `want`, or the ID of a category.
  TextColumn get subject => text()();

  /// Null when there is no limit from then on.
  IntColumn get amount =>
      integer().nullable().check(amount.isBiggerOrEqualValue(0))();

  @override
  Set<Column<Object>> get primaryKey => {fromMonth, subject};
}

/// Money that is owed to a bank. What is left of it is worked out from
/// [balance], the payments since [asOf], and the rate.
@DataClassName('LoanRow')
class Loans extends Table with Tracked {
  TextColumn get id => text()();
  TextColumn get name => text()();

  /// Still owed at the end of [asOf].
  IntColumn get balance => integer().check(balance.isBiggerOrEqualValue(0))();
  TextColumn get asOf => text().map(const DayConverter())();

  /// When [balance] was entered, in UTC milliseconds. Something extra that was
  /// noted on [asOf] before this is in it already.
  IntColumn get balanceAt => integer().clientDefault(nowMillis)();

  /// For a year, in hundredths of a percent.
  IntColumn get rate => integer().check(rate.isBetweenValues(0, 10000))();

  /// The EMI.
  IntColumn get payment => integer().check(payment.isBiggerThanValue(0))();

  /// The bill that pays it.
  TextColumn get seriesId => text().nullable().references(FixedSeries, #id)();

  /// The sum first borrowed, when the user knows it.
  IntColumn get original =>
      integer().nullable().check(original.isBiggerThanValue(0))();

  /// When it was marked as paid off, in UTC milliseconds.
  IntColumn get closedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Someone the user lends to or borrows from.
@DataClassName('PersonRow')
class People extends Table with Tracked {
  TextColumn get id => text()();
  TextColumn get name => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Money lent or borrowed, or its return. How much is still open is always
/// worked out from these.
@DataClassName('DebtMoveRow')
@TableIndex(name: 'debt_moves_by_person', columns: {#personId})
@TableIndex.sql(
  'CREATE INDEX debt_moves_by_entry ON debt_moves (entry_id) '
  'WHERE entry_id IS NOT NULL',
)
class DebtMoves extends Table with Tracked {
  TextColumn get id => text()();
  TextColumn get personId => text().references(People, #id)();
  TextColumn get monthId => text().references(BudgetMonths, #id)();
  TextColumn get kind => textEnum<DebtMoveKind>()();
  IntColumn get amount => integer().check(amount.isBiggerThanValue(0))();
  TextColumn get day => text().map(const DayConverter())();
  TextColumn get note => text().withDefault(const Constant(''))();

  /// False for what was owed before, or did not touch this month's money.
  BoolColumn get countsInMonth => boolean().withDefault(const Constant(true))();

  /// The user's own share of a bill that was split.
  TextColumn get entryId => text().nullable().references(Entries, #id)();

  /// Moves that were made together, so that they can be undone as one.
  TextColumn get batchId => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A festival, a wedding or the like, with one budget. It only groups expenses
/// and never changes what is left.
@DataClassName('OccasionRow')
class Occasions extends Table with Tracked {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get kind => textEnum<OccasionKind>()();
  IntColumn get budget =>
      integer().nullable().check(budget.isBiggerThanValue(0))();
  TextColumn get startDay => text().map(const DayConverter())();
  TextColumn get endDay => text().map(const DayConverter()).nullable()();

  /// The goal that saves for it.
  TextColumn get goalId => text().nullable().references(Goals, #id)();

  /// When it was marked as over, in UTC milliseconds.
  IntColumn get doneAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// One cost of an occasion, such as clothes or the hall.
@DataClassName('OccasionItemRow')
class OccasionItems extends Table with Tracked {
  TextColumn get id => text()();
  TextColumn get occasionId => text().references(Occasions, #id)();
  TextColumn get name => text()();
  IntColumn get planned => integer().check(planned.isBiggerOrEqualValue(0))();
  TextColumn get categoryId => text().nullable().references(Categories, #id)();

  /// Its place in the list.
  IntColumn get rank => integer()();

  /// When it was ticked off, in UTC milliseconds.
  IntColumn get doneAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
