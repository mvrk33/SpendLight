import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/calendar.dart';
import '../../domain/csv_codec.dart';
import '../../domain/csv_import.dart';
import '../../domain/debts.dart' show nameKey;
import '../../domain/models.dart';
import '../../domain/money.dart';
import '../db/app_database.dart';
import '../db/tables.dart' show nowMillis;
import '../stores/category_store.dart';
import '../stores/debt_store.dart';
import '../stores/goal_store.dart';
import '../stores/ledger_store.dart';
import '../stores/member_store.dart';
import '../stores/settings_store.dart';

/// The file uses another currency than this phone.
final class OtherCurrencyException implements Exception {
  const OtherCurrencyException(this.currency);

  final String currency;
}

/// Months in the file start on other days than here, so totals would differ.
final class OtherMonthsException implements Exception {
  const OtherMonthsException();
}

/// The file is not complete or was changed in a way that cannot be read.
final class BadFileException implements Exception {
  const BadFileException(this.line);

  final int line;
}

/// Exports everything that makes up the monthly totals, and imports it again.
class CsvStore {
  const CsvStore(this._db);

  static const _uuid = Uuid();
  static const _header = [
    'spendlight', 'id', 'month', 'date', 'name', 'amount', 'paid', //
    'status', 'category', 'group', 'refers_to', 'details',
  ];

  final AppDatabase _db;

  static bool isOwnFile(List<CsvRow> rows) =>
      rows.isNotEmpty && rows.first.cells.first == _header.first;

  /// [categoryName] gives the name to show for a category.
  Future<String> export({
    required String currency,
    required String Function(CategoryRow category) categoryName,
  }) => _db.transaction(() async {
    final exponent = currencyExponent(currency);
    String amount(int? minor) => minor == null ? '' : _decimal(minor, exponent);
    final calendar = await SettingsStore(_db).calendar();
    final categories = {
      for (final c in await _db.select(_db.categories).get()) c.id: c,
    };

    List<String> row(
      String type, {
      String id = '',
      String month = '',
      String date = '',
      String name = '',
      String amount = '',
      String paid = '',
      String status = '',
      String? categoryId,
      String refersTo = '',
      Map<String, Object?> details = const {},
    }) {
      final category = categories[categoryId];
      final extra = {...details, 'category': ?categoryId}
        ..removeWhere((_, value) => value == null);
      return [
        type,
        id,
        month,
        date,
        protectText(name),
        amount,
        paid,
        status,
        category == null ? '' : protectText(categoryName(category)),
        category == null || unsortedCategories.contains(category.builtIn)
            ? ''
            : category.bucket.name,
        refersTo,
        extra.isEmpty ? '' : jsonEncode(extra),
      ];
    }

    final series = {
      for (final s in await _db.select(_db.fixedSeries).get()) s.id: s,
    };
    Future<List<R>> live<T extends Table, R>(
      TableInfo<T, R> table,
      GeneratedColumn<int> deletedAt,
    ) => (_db.select(table)..where((_) => deletedAt.isNull())).get();

    final goals = await live(_db.goals, _db.goals.deletedAt);
    final bills = await live(_db.fixedItems, _db.fixedItems.deletedAt);
    final entries = await live(_db.entries, _db.entries.deletedAt);
    final loans = await live(_db.loans, _db.loans.deletedAt);
    final members = await live(_db.members, _db.members.deletedAt);
    final debts = await live(_db.debtMoves, _db.debtMoves.deletedAt);
    final occasions = await live(_db.occasions, _db.occasions.deletedAt);
    final occasionIds = {for (final o in occasions) o.id};
    final costs = [
      for (final i in await live(
        _db.occasionItems,
        _db.occasionItems.deletedAt,
      ))
        if (occasionIds.contains(i.occasionId)) i,
    ];
    // Whoever still owes something is needed for it, also when removed.
    final owing = {for (final m in debts) m.personId};
    final people = [
      for (final p in await _db.select(_db.people).get())
        if (p.deletedAt == null || owing.contains(p.id)) p,
    ];
    // What was removed is not in the file, so nothing in it may point there.
    final written = {
      ...occasionIds,
      for (final g in goals) g.id,
      for (final b in bills) b.seriesId,
      for (final e in entries) e.id,
      for (final l in loans) l.id,
      for (final m in members) m.id,
      for (final c in costs) c.id,
    };
    String? link(String? id) => written.contains(id) ? id : null;

    return writeCsv([
      _header,
      row(
        'file',
        name: currency,
        details: {
          'version': 3,
          'months': calendar.toStored(),
          // Only told here, which earlier versions of the app read past.
          'removedCategories': [
            for (final c in categories.values)
              if (c.deletedAt != null && c.builtIn != null) c.id,
          ],
        },
      ),
      for (final c in categories.values)
        if (c.deletedAt == null && !_isUntouched(c))
          row(
            'category',
            id: c.id,
            name: c.name ?? '',
            details: {
              'group': c.bucket.name,
              'icon': c.icon,
              'archivedAt': c.archivedAt,
              'order': c.sortOrder,
            },
          ),
      for (final m in await live(_db.budgetMonths, _db.budgetMonths.deletedAt))
        row(
          'month',
          id: m.id,
          month: m.id,
          date: '${m.startDay}',
          amount: amount(m.salaryOverride),
          status: m.salaryState.name,
          details: {
            'end': '${m.endDay}',
            'setUp': m.isSetUp,
            'carryIn': m.carryIn,
            'carryDecidedOn': m.carryDecidedOn,
            'receivedAt': m.salaryReceivedAt,
          },
        ),
      for (final r in await live(_db.salaryRates, _db.salaryRates.deletedAt))
        row(
          'salary',
          id: r.fromMonth,
          month: r.fromMonth,
          amount: amount(r.amount),
        ),
      for (final a in await live(_db.goalAmounts, _db.goalAmounts.deletedAt))
        row(
          'goal_amount',
          id: a.fromMonth,
          month: a.fromMonth,
          amount: amount(a.amount),
        ),
      for (final g in goals)
        row(
          'goal',
          id: g.id,
          date: g.date == null ? '' : '${g.date}',
          name: g.name,
          amount: amount(g.target),
          status: g.state.name,
          details: {
            'type': g.type.name,
            'opening': g.opening,
            'monthly': g.monthly,
            'rank': g.rank,
            'repeatMonths': g.repeatMonths,
            'dueDay': g.dueDay,
          },
        ),
      for (final m in await live(_db.goalMoves, _db.goalMoves.deletedAt))
        row(
          switch (m.kind) {
            GoalMoveKind.setAside => 'set_aside',
            GoalMoveKind.takeOut => 'take_out',
          },
          id: m.id,
          month: m.monthId,
          date: '${m.day}',
          amount: amount(m.amount),
          refersTo: m.goalId,
          details: {'savedAt': m.createdAt, 'income': m.batchId},
        ),
      for (final m in members)
        row(
          'member',
          id: m.id,
          name: m.name,
          details: {'colour': m.colour, 'order': m.sortOrder},
        ),
      for (final i in bills)
        row(
          'fixed',
          id: i.id,
          month: i.monthId,
          date: i.dueDate == null ? '' : '${i.dueDate}',
          name: i.name,
          amount: amount(i.planned),
          paid: amount(i.actual),
          status: i.status.name,
          categoryId: i.categoryId,
          details: {
            'series': i.seriesId,
            'occurrence': i.occurrence,
            'dueDay': series[i.seriesId]?.dueDay,
            'for': link(series[i.seriesId]?.memberId),
            'lastDay': series[i.seriesId]?.lastDay?.toString(),
            'reminder': switch (series[i.seriesId]?.reminder) {
              null || BillReminder.toPay => null,
              final reminder => reminder.name,
            },
            ..._rhythmOf(series[i.seriesId]),
            'paidAt': i.paidAt,
            'goal': i.goalId,
            'fromGoal': i.fromGoal == 0 ? null : i.fromGoal,
          },
        ),
      for (final e in entries)
        row(
          switch (e.kind) {
            EntryKind.expense => 'expense',
            EntryKind.moneyBack => 'money_back',
            EntryKind.income => 'income',
          },
          id: e.id,
          month: e.monthId,
          date: '${e.day}',
          name: e.note,
          amount: amount(e.amount),
          categoryId: e.categoryId,
          refersTo: e.refersTo ?? '',
          details: {
            'savedAt': e.createdAt,
            'goal': e.goalId,
            'fromGoal': e.fromGoal == 0 ? null : e.fromGoal,
            'loan': link(e.loanId),
            'occasion': link(e.occasionId),
            'cost': link(e.occasionItemId),
            'for': link(e.memberId),
          },
        ),
      for (final l in loans)
        row(
          'loan',
          id: l.id,
          date: '${l.asOf}',
          name: l.name,
          amount: amount(l.balance),
          details: {
            'rate': l.rate,
            'payment': l.payment,
            'series': link(l.seriesId),
            'original': l.original,
            'balanceAt': l.balanceAt,
            'closedAt': l.closedAt,
          },
        ),
      for (final p in people)
        row(
          'person',
          id: p.id,
          name: p.name,
          details: {'removedAt': p.deletedAt},
        ),
      for (final m in debts)
        row(
          _debtTypes[m.kind]!,
          id: m.id,
          month: m.monthId,
          date: '${m.day}',
          name: m.note,
          amount: amount(m.amount),
          refersTo: m.personId,
          details: {
            'savedAt': m.createdAt,
            // Only said where it is not so.
            'counts': m.countsInMonth ? null : false,
            'share': link(m.entryId),
            'batch': m.batchId,
          },
        ),
      for (final o in occasions)
        row(
          'occasion',
          id: o.id,
          date: '${o.startDay}',
          name: o.name,
          amount: amount(o.budget),
          status: o.kind.name,
          details: {
            'end': o.endDay?.toString(),
            'goal': link(o.goalId),
            'doneAt': o.doneAt,
          },
        ),
      for (final i in costs)
        row(
          'occasion_cost',
          id: i.id,
          name: i.name,
          amount: amount(i.planned),
          categoryId: i.categoryId,
          refersTo: i.occasionId,
          details: {'rank': i.rank, 'doneAt': i.doneAt},
        ),
      for (final c in await live(
        _db.balanceChecks,
        _db.balanceChecks.deletedAt,
      ))
        row(
          'balance_check',
          id: c.id,
          month: c.monthId,
          date: '${c.day}',
          amount: amount(c.inHand),
          details: {'checkedAt': c.checkedAt},
        ),
    ]);
  });

  static const _debtTypes = {
    DebtMoveKind.lent: 'lent',
    DebtMoveKind.gotBack: 'got_back',
    DebtMoveKind.borrowed: 'borrowed',
    DebtMoveKind.paidBack: 'paid_back',
  };

  /// Nothing for an ordinary monthly bill.
  static Map<String, Object?> _rhythmOf(FixedSeriesRow? series) =>
      series == null
      ? const {}
      : {
          'repeat': series.repeat == BillRepeat.month
              ? null
              : series.repeat.name,
          'every': series.every == 1 ? null : series.every,
          'firstDue': series.firstDue?.toString(),
        };

  static Day? _dayIn(Object? text) =>
      text == null ? null : Day.parse(text as String);

  /// Whether a category is as the app made it. Its place in the list does not
  /// matter.
  static bool _isUntouched(CategoryRow c) =>
      c.name == null &&
      c.icon == null &&
      c.archivedAt == null &&
      builtInCategories.any((b) => b.$1 == c.builtIn && b.$2 == c.bucket);

  /// Brings back a file from [export]. What is already here stays as it is, so
  /// importing a file twice adds nothing. All or nothing.
  Future<({int added, int skipped})> importOwn(
    List<CsvRow> rows,
  ) => _db.transaction(() async {
    final settings = SettingsStore(_db);
    var added = 0;
    var skipped = 0;
    var line = rows.first.line;
    try {
      final about = _Row(rows[1].cells);
      final currency = about.name;
      final exponent = currencyExponent(currency);
      final calendar = MonthCalendar.fromStored(about.details['months']);
      if (about.type != 'file' || (about.details['version']! as int) > 3) {
        throw const FormatException();
      }

      final wasEmpty = !await LedgerStore(_db).hasAmounts();
      if (!wasEmpty) {
        final own = await settings.currency();
        if (own != null && own != currency) {
          throw OtherCurrencyException(currency);
        }
        final months = await settings.calendar();
        if (jsonEncode(months.toStored()) != jsonEncode(calendar.toStored())) {
          // The history can differ while every month in use is the same.
          await _adopt(calendar);
        }
      } else {
        await settings.setCurrency(currency);
        await _adopt(calendar, evenIfUsed: true);
      }
      await settings.markSetUp();
      await _db.customStatement('PRAGMA defer_foreign_keys = ON');

      // Expenses are most of a file. Asking the database about each one alone
      // would take minutes for years of them.
      final live = <String>{};
      final removed = <String>{};
      for (final row
          in await _db
              .customSelect(
                'SELECT id, deleted_at IS NULL AS live FROM entries',
              )
              .get()) {
        (row.read<int>('live') == 1 ? live : removed).add(
          row.read<String>('id'),
        );
      }
      // An expense that is here already keeps its own shares, or a part of it
      // could be owed and spent as well.
      final keepsShares = {...live};
      // The same for what a bill was like in a month.
      final hadBills = {
        for (final row
            in await _db
                .customSelect(
                  'SELECT DISTINCT month_id, series_id FROM fixed_items '
                  'WHERE deleted_at IS NULL',
                )
                .get())
          (row.read<String>('month_id'), row.read<String>('series_id')),
      };
      // Who has the same name here is the same person.
      final people = [
        for (final person in await (_db.select(
          _db.people,
        )..where((p) => p.deletedAt.isNull())).get())
          (id: person.id, name: nameKey(person.name)),
      ];
      final personIds = <String, String>{};
      final family = [
        for (final one in await MemberStore(_db).all())
          (id: one.id, name: nameKey(one.name)),
      ];
      final memberIds = <String, String>{};
      final entries = <EntriesCompanion>[];
      final replaced = <String>[];
      final categories = <(Object?, String, String), String?>{};

      int amount(String text) => text.isEmpty
          ? throw const FormatException()
          : parseMinor(text, exponent: exponent) ??
                (throw const FormatException());
      int? optional(String text) => text.isEmpty ? null : amount(text);

      for (final raw in rows.skip(2)) {
        line = raw.line;
        final row = _Row(raw.cells);
        if (row.type == 'category') {
          await _restoreCategory(row);
          continue;
        }
        final isNew = switch (row.type) {
          'month' => await _addMonth(
            BudgetMonthsCompanion.insert(
              id: row.id,
              startDay: Day.parse(row.date),
              endDay: Day.parse(row.details['end']! as String),
              salaryOverride: Value(optional(row.amount)),
              salaryState: Value(SalaryState.values.byName(row.status)),
              salaryReceivedAt: Value(row.details['receivedAt'] as int?),
              isSetUp: Value(row.details['setUp'] == true),
              carryIn: Value(row.details['carryIn'] as int? ?? 0),
              carryDecidedOn: Value(row.details['carryDecidedOn'] as int?),
            ),
          ),
          'salary' => await _addNew(
            _db.salaryRates,
            _db.salaryRates.fromMonth.equals(row.id),
            SalaryRatesCompanion.insert(
              fromMonth: row.id,
              amount: amount(row.amount),
            ),
          ),
          'goal_amount' => await _addNew(
            _db.goalAmounts,
            _db.goalAmounts.fromMonth.equals(row.id),
            GoalAmountsCompanion.insert(
              fromMonth: row.id,
              amount: amount(row.amount),
            ),
          ),
          'goal' => await _addNew(
            _db.goals,
            _db.goals.id.equals(row.id),
            GoalsCompanion.insert(
              id: row.id,
              name: row.name,
              type: GoalType.values.byName(row.details['type']! as String),
              target: amount(row.amount),
              opening: Value(row.details['opening'] as int? ?? 0),
              date: Value(row.date.isEmpty ? null : Day.parse(row.date)),
              dueDay: Value(row.details['dueDay'] as int?),
              monthly: Value(row.details['monthly'] as int?),
              rank: row.details['rank'] as int? ?? 1000,
              repeatMonths: Value(row.details['repeatMonths'] as int?),
              state: Value(GoalState.values.byName(row.status)),
            ),
          ),
          'set_aside' || 'take_out' => await _addNew(
            _db.goalMoves,
            _db.goalMoves.id.equals(row.id),
            GoalMovesCompanion.insert(
              id: row.id,
              goalId: row.refersTo,
              monthId: row.month,
              kind: row.type == 'set_aside'
                  ? GoalMoveKind.setAside
                  : GoalMoveKind.takeOut,
              amount: amount(row.amount),
              day: Day.parse(row.date),
              batchId: Value(row.details['income'] as String?),
              createdAt: Value(row.details['savedAt'] as int? ?? nowMillis()),
            ),
          ),
          'fixed'
              when row.details['occurrence'] == 0 &&
                  hadBills.contains((row.month, row.details['series'])) =>
            false,
          'fixed' => await _addFixed(row, amount, optional, memberIds),
          'expense' || 'money_back' || 'income' => await () async {
            // What the table would refuse, while the line is still known.
            final fromGoal = row.details['fromGoal'] as int? ?? 0;
            if (amount(row.amount) <= 0 || fromGoal < 0) {
              throw const FormatException();
            }
            if (!live.add(row.id)) return false;
            if (removed.remove(row.id)) replaced.add(row.id);
            final key = (row.details['category'], row.category, row.group);
            if (!categories.containsKey(key)) {
              categories[key] = await _categoryOf(row);
            }
            entries.add(
              EntriesCompanion.insert(
                id: row.id,
                monthId: row.month,
                kind: switch (row.type) {
                  'expense' => EntryKind.expense,
                  'income' => EntryKind.income,
                  _ => EntryKind.moneyBack,
                },
                amount: amount(row.amount),
                day: Day.parse(row.date),
                categoryId: Value(categories[key]),
                note: Value(row.name),
                refersTo: Value(row.refersTo.isEmpty ? null : row.refersTo),
                goalId: Value(row.details['goal'] as String?),
                fromGoal: Value(fromGoal),
                loanId: Value(row.details['loan'] as String?),
                occasionId: Value(row.details['occasion'] as String?),
                occasionItemId: Value(row.details['cost'] as String?),
                memberId: Value(
                  memberIds[row.details['for']] ??
                      row.details['for'] as String?,
                ),
                createdAt: Value(row.details['savedAt'] as int? ?? nowMillis()),
              ),
            );
            return true;
          }(),
          'loan' => await _addNew(
            _db.loans,
            _db.loans.id.equals(row.id),
            LoansCompanion.insert(
              id: row.id,
              name: row.name,
              balance: amount(row.amount),
              asOf: Day.parse(row.date),
              rate: row.details['rate']! as int,
              payment: row.details['payment']! as int,
              seriesId: Value(await _billOfLoan(row)),
              original: Value(row.details['original'] as int?),
              balanceAt: Value(row.details['balanceAt'] as int? ?? nowMillis()),
              closedAt: Value(row.details['closedAt'] as int?),
            ),
          ),
          'member' => await () async {
            final name = nameKey(row.name);
            final same = family.where((one) => one.name == name).firstOrNull;
            if (same != null && same.id != row.id) {
              memberIds[row.id] = same.id;
              return false;
            }
            return _addNew(
              _db.members,
              _db.members.id.equals(row.id),
              MembersCompanion.insert(
                id: row.id,
                name: row.name,
                colour: row.details['colour'] as int? ?? 0,
                sortOrder: row.details['order'] as int? ?? 1000,
              ),
            );
          }(),
          'person' => await () async {
            if (!people.any((person) => person.id == row.id)) {
              final name = nameKey(row.name);
              final same = people.where((p) => p.name == name).firstOrNull;
              if (same != null) {
                personIds[row.id] = same.id;
                return false;
              }
            }
            final removedAt = row.details['removedAt'] as int?;
            // Out of the list there, which changes nothing here.
            if (removedAt != null &&
                await DebtStore(_db).person(row.id) != null) {
              return false;
            }
            return _addNew(
              _db.people,
              _db.people.id.equals(row.id),
              PeopleCompanion.insert(
                id: row.id,
                name: row.name,
                deletedAt: Value(removedAt),
              ),
            );
          }(),
          'lent' ||
          'got_back' ||
          'borrowed' ||
          'paid_back' when keepsShares.contains(row.details['share']) => false,
          'lent' || 'got_back' || 'borrowed' || 'paid_back' => await _addNew(
            _db.debtMoves,
            _db.debtMoves.id.equals(row.id),
            DebtMovesCompanion.insert(
              id: row.id,
              personId: personIds[row.refersTo] ?? row.refersTo,
              monthId: row.month,
              kind: _debtTypes.entries
                  .firstWhere((type) => type.value == row.type)
                  .key,
              amount: amount(row.amount),
              day: Day.parse(row.date),
              note: Value(row.name),
              countsInMonth: Value(row.details['counts'] as bool? ?? true),
              entryId: Value(row.details['share'] as String?),
              batchId: Value(row.details['batch'] as String?),
              createdAt: Value(row.details['savedAt'] as int? ?? nowMillis()),
            ),
          ),
          'occasion' => await _addNew(
            _db.occasions,
            _db.occasions.id.equals(row.id),
            OccasionsCompanion.insert(
              id: row.id,
              name: row.name,
              kind: OccasionKind.values.byName(row.status),
              budget: Value(optional(row.amount)),
              startDay: Day.parse(row.date),
              endDay: Value(_dayIn(row.details['end'])),
              goalId: Value(row.details['goal'] as String?),
              doneAt: Value(row.details['doneAt'] as int?),
            ),
          ),
          'occasion_cost' => await _addNew(
            _db.occasionItems,
            _db.occasionItems.id.equals(row.id),
            OccasionItemsCompanion.insert(
              id: row.id,
              occasionId: row.refersTo,
              name: row.name,
              planned: amount(row.amount),
              categoryId: Value(await _categoryOf(row)),
              rank: row.details['rank'] as int? ?? 1000,
              doneAt: Value(row.details['doneAt'] as int?),
            ),
          ),
          'balance_check' => await _addNew(
            _db.balanceChecks,
            _db.balanceChecks.id.equals(row.id),
            BalanceChecksCompanion.insert(
              id: row.id,
              monthId: row.month,
              day: Day.parse(row.date),
              checkedAt: row.details['checkedAt']! as int,
              inHand: amount(row.amount),
            ),
          ),
          _ => throw const FormatException(),
        };
        isNew ? added++ : skipped++;
      }
      line = 0;
      await _db.batch((batch) {
        for (final id in replaced) {
          batch.deleteWhere(_db.entries, (e) => e.id.equals(id));
        }
        batch.insertAll(_db.entries, entries);
      });
      if (wasEmpty) await _removeCategories(about.details['removedCategories']);
      // Somebody whose shares were all left out would only block their name, and
      // who owes something by now is no longer out of the list.
      await DebtStore(_db).tidyAll();
      final broken = await _db.customSelect('PRAGMA foreign_key_check').get();
      if (broken.isNotEmpty) throw const FormatException();
      // Together with what is here already, a goal could have paid too much.
      await GoalStore(_db).expectEnoughIn({
        for (final goal in await _db.select(_db.goals).get()) goal.id,
      });
    } on NotEnoughInGoalException {
      rethrow;
    } on OtherCurrencyException {
      rethrow;
    } on OtherMonthsException {
      rethrow;
    } on Object {
      throw BadFileException(line);
    }
    return (added: added, skipped: skipped);
  });

  /// Uses [calendar] from now on. Refuses when a month that holds something
  /// would get other days, unless [evenIfUsed].
  Future<void> _adopt(MonthCalendar calendar, {bool evenIfUsed = false}) async {
    for (final month in await _db.select(_db.budgetMonths).get()) {
      final period = _periodWithId(calendar, month.id);
      if (period != null &&
          period.start == month.startDay &&
          period.end == month.endDay) {
        continue;
      }
      final used = await _db
          .customSelect(
            'SELECT EXISTS(SELECT 1 FROM entries WHERE month_id = ?1 '
            'AND deleted_at IS NULL) OR EXISTS(SELECT 1 FROM fixed_items '
            // What is only kept of a bill has no day.
            'WHERE month_id = ?1 AND occurrence > 0 AND deleted_at IS NULL) '
            'OR EXISTS(SELECT 1 FROM balance_checks WHERE month_id = ?1 '
            'AND deleted_at IS NULL) OR EXISTS(SELECT 1 FROM goal_moves '
            'WHERE month_id = ?1 AND deleted_at IS NULL) '
            'OR EXISTS(SELECT 1 FROM debt_moves '
            'WHERE month_id = ?1 AND deleted_at IS NULL) AS used',
            variables: [Variable(month.id)],
          )
          .getSingle();
      if (!evenIfUsed && used.read<int>('used') == 1) {
        throw const OtherMonthsException();
      }
      if (period == null) continue;
      await (_db.update(
        _db.budgetMonths,
      )..where((m) => m.id.equals(month.id))).write(
        BudgetMonthsCompanion(
          startDay: Value(period.start),
          endDay: Value(period.end),
        ),
      );
    }
    await SettingsStore(_db).setCalendar(calendar);
  }

  static Period? _periodWithId(MonthCalendar calendar, String id) {
    final [year, month] = id.split('-').map(int.parse).toList();
    final period = calendar.containing(Day.clamped(year, month, 31));
    return period.id == id ? period : null;
  }

  /// A month that was only touched, such as by looking at setup, takes over
  /// what the file knows about it. That is something new only when the file knows
  /// more.
  Future<bool> _addMonth(BudgetMonthsCompanion row) async {
    final id = row.id.value;
    final here = await (_db.select(
      _db.budgetMonths,
    )..where((m) => m.id.equals(id))).getSingleOrNull();
    if (here == null) {
      await _db.into(_db.budgetMonths).insert(row);
      return true;
    }
    final isUntouched =
        here.deletedAt != null ||
        (here.salaryOverride == null &&
            here.salaryState == SalaryState.expected &&
            !here.isSetUp &&
            here.carryIn == 0 &&
            here.carryDecidedOn == null);
    if (!isUntouched) return false;
    final knowsMore =
        row.startDay.value != here.startDay ||
        row.endDay.value != here.endDay ||
        row.salaryOverride.value != null ||
        row.salaryState.value != SalaryState.expected ||
        row.isSetUp.value ||
        row.carryIn.value != 0 ||
        row.carryDecidedOn.value != null;
    if (here.deletedAt == null && !knowsMore) return false;
    await (_db.update(_db.budgetMonths)..where((m) => m.id.equals(id))).write(
      row.copyWith(deletedAt: const Value(null), updatedAt: Value(nowMillis())),
    );
    return true;
  }

  /// Removes the built-in categories that were removed where the file is from.
  /// Only on a phone that had no amounts, and never one that is used or
  /// the last one.
  Future<void> _removeCategories(Object? ids) async {
    if (ids is! List) return;
    final store = CategoryStore(_db);
    for (final category in await store.offered()) {
      if (!ids.contains(category.id) ||
          !_isUntouched(category) ||
          await store.uses(category.id) > 0) {
        continue;
      }
      final other = (await store.offered())
          .where((c) => c.id != category.id)
          .firstOrNull;
      if (other != null) await store.delete(category.id, moveTo: other.id);
    }
  }

  Future<void> _restoreCategory(_Row row) async {
    final here = await (_db.select(
      _db.categories,
    )..where((c) => c.id.equals(row.id))).getSingleOrNull();
    // What was changed on this phone wins.
    if (here != null && here.deletedAt == null && !_isUntouched(here)) return;
    final change = CategoriesCompanion(
      name: Value(row.name.isEmpty ? null : row.name),
      bucket: Value(Bucket.values.byName(row.details['group']! as String)),
      icon: Value(row.details['icon'] as String?),
      archivedAt: Value(row.details['archivedAt'] as int?),
      deletedAt: const Value(null),
      updatedAt: Value(nowMillis()),
    );
    if (here != null) {
      await (_db.update(
        _db.categories,
      )..where((c) => c.id.equals(row.id))).write(change);
    } else {
      await _db
          .into(_db.categories)
          .insert(
            change.copyWith(
              id: Value(row.id),
              sortOrder: Value(row.details['order'] as int? ?? 1000),
            ),
          );
    }
  }

  Future<bool> _addFixed(
    _Row row,
    int Function(String) amount,
    int? Function(String) optional,
    Map<String, String> memberIds,
  ) async {
    final seriesId = row.details['series']! as String;
    await _db
        .into(_db.fixedSeries)
        .insert(
          FixedSeriesCompanion.insert(
            id: seriesId,
            dueDay: Value(row.details['dueDay'] as int?),
            lastDay: Value(switch (row.details['lastDay']) {
              final String day => Day.parse(day),
              _ => null,
            }),
            reminder: Value(
              BillReminder.values.asNameMap()[row.details['reminder']] ??
                  BillReminder.toPay,
            ),
            repeat: Value(
              BillRepeat.values.byName(
                row.details['repeat'] as String? ?? BillRepeat.month.name,
              ),
            ),
            every: Value(row.details['every'] as int? ?? 1),
            firstDue: Value(_dayIn(row.details['firstDue'])),
            memberId: Value(
              memberIds[row.details['for']] ?? row.details['for'] as String?,
            ),
          ),
          mode: InsertMode.insertOrIgnore,
        );
    final occurrence = row.details['occurrence']! as int;
    // The same bill in the same month under another ID is still the same bill.
    final same =
        _db.fixedItems.id.equals(row.id) |
        (_db.fixedItems.monthId.equals(row.month) &
            _db.fixedItems.seriesId.equals(seriesId) &
            _db.fixedItems.occurrence.equals(occurrence));
    return _addNew(
      _db.fixedItems,
      same,
      FixedItemsCompanion.insert(
        id: row.id,
        monthId: row.month,
        seriesId: seriesId,
        occurrence: Value(occurrence),
        name: row.name,
        categoryId: await _categoryOf(row) ?? 'builtin-other',
        planned: amount(row.amount),
        actual: Value(optional(row.paid)),
        status: Value(FixedStatus.values.byName(row.status)),
        dueDate: Value(row.date.isEmpty ? null : Day.parse(row.date)),
        paidAt: Value(row.details['paidAt'] as int?),
        goalId: Value(row.details['goal'] as String?),
        fromGoal: Value(row.details['fromGoal'] as int? ?? 0),
      ),
    );
  }

  /// The bill that pays a loan. One that already pays another loan here, or no
  /// longer comes every month, cannot.
  Future<String?> _billOfLoan(_Row row) async {
    final id = row.details['series'] as String?;
    if (id == null || row.details['closedAt'] != null) return id;
    final series = await (_db.select(
      _db.fixedSeries,
    )..where((s) => s.id.equals(id))).getSingle();
    final others =
        await (_db.select(_db.loans)..where(
              (l) =>
                  l.seriesId.equals(id) &
                  l.id.equals(row.id).not() &
                  l.closedAt.isNull() &
                  l.deletedAt.isNull(),
            ))
            .get();
    return series.rhythm.isMonthly && others.isEmpty ? id : null;
  }

  /// Adds a row unless a live one is there. A removed one is replaced.
  Future<bool> _addNew<T extends Table, R>(
    TableInfo<T, R> table,
    Expression<bool> isSame,
    Insertable<R> row,
  ) async {
    final deletedAt = table.columnsByName['deleted_at']!;
    final live = await (_db.select(
      table,
    )..where((_) => isSame & deletedAt.isNull())).get();
    if (live.isNotEmpty) return false;
    await (_db.delete(
      table,
    )..where((_) => isSame & deletedAt.isNotNull())).go();
    await _db.into(table).insert(row);
    return true;
  }

  Future<String?> _categoryOf(_Row row) async {
    final id = row.details['category'] as String?;
    if (id == null) return null;
    final known = await (_db.select(
      _db.categories,
    )..where((c) => c.id.equals(id) & c.deletedAt.isNull())).getSingleOrNull();
    if (known != null) return id;
    final byName =
        await (_db.select(_db.categories)
              ..where((c) => c.name.equals(row.category) & c.deletedAt.isNull())
              ..limit(1))
            .getSingleOrNull();
    if (byName != null) return byName.id;
    await (_db.delete(_db.categories)..where((c) => c.id.equals(id))).go();
    await _db
        .into(_db.categories)
        .insert(
          CategoriesCompanion.insert(
            id: id,
            name: Value(row.category),
            bucket: row.group == 'need' ? Bucket.need : Bucket.want,
            sortOrder: 1000,
          ),
        );
    return id;
  }

  /// How often each entry is already there, to find duplicates.
  Future<Map<String, int>> existingKeys() async {
    final keys = <String, int>{};
    for (final entry in await (_db.select(
      _db.entries,
    )..where((e) => e.deletedAt.isNull())).get()) {
      if (entry.kind == EntryKind.moneyBack) continue;
      final key = entryKey(
        entry.day,
        entry.amount,
        isIncome: entry.kind == EntryKind.income,
        note: entry.note,
      );
      keys[key] = (keys[key] ?? 0) + 1;
    }
    return keys;
  }

  /// Adds entries from another app as one batch, and returns its ID for Undo.
  /// [categoryIds] maps names in the file to categories here.
  Future<String> importEntries(
    List<ImportEntry> entries, {
    required MonthCalendar calendar,
    required Map<String, String> categoryIds,
    required String otherwise,
  }) => _db.transaction(() async {
    final batchId = _uuid.v4();
    final months = {for (final e in entries) calendar.containing(e.day)};
    // Purchases from the day of a balance check that was short were most likely
    // part of what was missing.
    final checks = <Day, int>{};
    for (final month in months) {
      final data = await LedgerStore(_db).month(month, calendar);
      final check = data.check;
      if (check != null && data.summary(check.day).untracked > 0) {
        checks[check.day] = check.checkedAt;
      }
    }
    await _db.batch((batch) {
      for (final month in months) {
        batch.insert(
          _db.budgetMonths,
          BudgetMonthsCompanion.insert(
            id: month.id,
            startDay: month.start,
            endDay: month.end,
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
      for (final entry in entries) {
        batch.insert(
          _db.entries,
          EntriesCompanion.insert(
            id: _uuid.v4(),
            monthId: calendar.containing(entry.day).id,
            kind: entry.isIncome ? EntryKind.income : EntryKind.expense,
            amount: entry.amount,
            day: entry.day,
            categoryId: Value(
              entry.isIncome
                  ? null
                  : categoryIds[entry.category.toLowerCase()] ?? otherwise,
            ),
            note: Value(entry.note),
            batchId: Value(batchId),
            createdAt: Value(checks[entry.day] ?? nowMillis()),
          ),
        );
      }
    });
    return batchId;
  });

  /// Takes back one import. Entries that got money back or were split since then
  /// stay.
  Future<void> undoImport(String batchId) => _db.customUpdate(
    'UPDATE entries SET deleted_at = ?1, updated_at = ?1 '
    'WHERE batch_id = ?2 AND deleted_at IS NULL AND id NOT IN '
    '(SELECT refers_to FROM entries '
    'WHERE refers_to IS NOT NULL AND deleted_at IS NULL) AND id NOT IN '
    '(SELECT entry_id FROM debt_moves '
    'WHERE entry_id IS NOT NULL AND deleted_at IS NULL)',
    variables: [Variable(nowMillis()), Variable(batchId)],
    updates: {_db.entries},
  );

  static String _decimal(int minor, int exponent) {
    final size = pow10(exponent);
    final sign = minor < 0 ? '-' : '';
    final whole = '$sign${minor.abs() ~/ size}';
    if (exponent == 0) return whole;
    return '$whole.${'${minor.abs() % size}'.padLeft(exponent, '0')}';
  }
}

class _Row {
  _Row(this._cells);

  final List<String> _cells;

  String _at(int index) => index < _cells.length ? _cells[index] : '';

  String get type => _at(0);
  String get id => _at(1);
  String get month => _at(2);
  String get date => _at(3);
  String get name => restoreText(_at(4));
  String get amount => _at(5);
  String get paid => _at(6);
  String get status => _at(7);
  String get category => restoreText(_at(8));
  String get group => _at(9);
  String get refersTo => _at(10);
  late final Map<String, Object?> details = _at(11).isEmpty
      ? const {}
      : jsonDecode(_at(11)) as Map<String, Object?>;
}
