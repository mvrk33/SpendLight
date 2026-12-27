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
/// stay for Undo, and so that sync could be added later.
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

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A fixed expense in one month, with its own name and amounts, so editing one
/// month never changes another. It holds its own payment, so the payment cannot
/// be counted anywhere else.
@DataClassName('FixedItemRow')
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

  /// The import that added it, so that the import can be undone as one.
  TextColumn get batchId => text().nullable()();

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
