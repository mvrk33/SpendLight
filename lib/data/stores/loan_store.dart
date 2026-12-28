import 'dart:math';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/calendar.dart';
import '../../domain/loan_plan.dart';
import '../../domain/models.dart';
import '../../domain/note_key.dart';
import '../db/app_database.dart';
import '../db/reloading.dart';
import '../db/tables.dart' show nowMillis;
import 'category_store.dart';
import 'ledger_store.dart';
import 'settings_store.dart';

/// The bill that pays a loan, or could.
final class LoanBill {
  const LoanBill({
    required this.seriesId,
    required this.itemId,
    required this.name,
    required this.planned,
    required this.categoryId,
    required this.dueDay,
    required this.lastDay,
  });

  final String seriesId;

  /// Its payment in the latest month it is in. Null when that only keeps it for
  /// the month in which it is due next.
  final String? itemId;
  final String name;
  final int planned;
  final String categoryId;
  final int? dueDay;
  final Day? lastDay;
}

/// Something extra that was paid, and when it was noted.
typedef _Extra = ({LoanPayment payment, int at});

/// A bill to make for a new loan.
typedef NewLoanBill = ({Period period, MonthCalendar calendar, int? dueDay});

/// A loan with what was paid since its balance was known.
final class LoanView {
  LoanView({
    required this.loan,
    required this.bill,
    required this.steps,
    required this.lastPaid,
  });

  final LoanRow loan;
  final LoanBill? bill;

  /// Every EMI and extra payment since [LoanRow.asOf], oldest first.
  final List<LoanStep> steps;

  /// The due date of the latest EMI that was paid.
  final Day? lastPaid;

  bool get isClosed => loan.closedAt != null;

  /// Still owed now, as far as the payments are known here.
  int get balance => steps.isEmpty ? loan.balance : steps.last.balance;

  /// Whether [balance] is only what rounding left after an EMI. No other EMI
  /// comes for it, but only the bank knows whether it is settled.
  bool get isLittleLeft =>
      balance > 0 &&
      steps.isNotEmpty &&
      !steps.last.payment.isExtra &&
      LoanSchedule.isLittle(balance, loan.payment);

  int get dueDay => bill?.dueDay ?? loan.asOf.day;

  Day nextPayment(Day today) => nextLoanPayment(
    asOf: loan.asOf,
    today: today,
    dueDay: dueDay,
    lastPaid: lastPaid,
  );

  LoanSchedule schedule(Day today) => LoanSchedule.of(
    balance: balance,
    rate: loan.rate,
    payment: loan.payment,
    first: nextPayment(today),
    dueDay: dueDay,
  );

  /// What the last payment of the bill should be, when it is something else now.
  Day? billEnd(LoanSchedule schedule, MonthCalendar calendar) {
    final bill = this.bill;
    final last = schedule.last;
    if (bill == null || last == null || isClosed) return null;
    final now = bill.lastDay;
    // No whole EMI more for the little that rounding leaves.
    if (isLittleLeft ||
        now != null && LoanSchedule.isLittle(balance, loan.payment)) {
      return null;
    }
    final end = loanBillEnd(last, dueDay: dueDay, calendar: calendar);
    return now != null && calendar.containing(now).contains(end) ? null : end;
  }
}

/// The bill already pays another loan, or does not come every month.
final class BillNotFreeException implements Exception {
  const BillNotFreeException();
}

/// What [LoanStore.undoClose] needs.
final class ClosedLoan {
  const ClosedLoan._(this._id, this._end);

  final String _id;

  /// How its bill was ended. Null when there was nothing to end.
  final BillEnd? _end;
}

/// Reads and changes loans. Every change is one transaction.
///
/// A loan never touches the money of a month. Its EMI counts there as a bill,
/// and an extra payment as an expense. Here they only tell what is still owed.
class LoanStore {
  LoanStore(this._db);

  static const _uuid = Uuid();

  final AppDatabase _db;

  /// Every loan, those that are paid off last.
  Stream<List<LoanView>> watch() => reloading(_db, [
    _db.loans,
    _db.fixedSeries,
    _db.fixedItems,
    _db.entries,
  ], all);

  Future<LoanView?> one(String id) async =>
      (await all()).where((view) => view.loan.id == id).firstOrNull;

  Future<List<LoanView>> all() => _db.transaction(() async {
    final loans =
        await (_db.select(_db.loans)
              ..where((l) => l.deletedAt.isNull())
              ..orderBy([
                (l) => OrderingTerm(
                  expression: l.closedAt,
                  mode: OrderingMode.desc,
                  nulls: NullsOrder.first,
                ),
                (l) => OrderingTerm.asc(l.createdAt),
                (l) => OrderingTerm.asc(l.rowId),
              ]))
            .get();
    if (loans.isEmpty) return const [];
    final series = {for (final loan in loans) ?loan.seriesId};
    final items = <String, List<FixedItemRow>>{};
    for (final item
        in await (_db.select(_db.fixedItems)
              ..where((i) => i.seriesId.isIn(series) & i.deletedAt.isNull())
              ..orderBy([
                (i) => OrderingTerm.asc(i.monthId),
                (i) => OrderingTerm.asc(i.occurrence),
              ]))
            .get()) {
      (items[item.seriesId] ??= []).add(item);
    }
    final bills = {
      for (final row in await (_db.select(
        _db.fixedSeries,
      )..where((s) => s.id.isIn(series))).get())
        if (items[row.id] case final items?) row.id: _billOf(row, items),
    };
    final extras = await _extras({for (final loan in loans) loan.id});
    return [
      for (final loan in loans)
        _view(
          loan,
          bills[loan.seriesId],
          items[loan.seriesId] ?? const [],
          extras[loan.id] ?? const [],
        ),
    ];
  });

  /// [items] are in order, with what is kept of a month before its payments.
  static LoanBill _billOf(FixedSeriesRow series, List<FixedItemRow> items) {
    final latest = items.last;
    // It has every change, also one that came after the last payment.
    final now = items.firstWhere(
      (i) => i.monthId == latest.monthId && i.occurrence == 0,
      orElse: () => latest,
    );
    return LoanBill(
      seriesId: series.id,
      itemId: latest.occurrence == 0 ? null : latest.id,
      name: now.name,
      planned: now.planned,
      categoryId: now.categoryId,
      dueDay: series.dueDay,
      lastDay: series.lastDay,
    );
  }

  /// An EMI counts from the day it is due, not from when it was ticked. Banks
  /// take it on that day, and many people tick it later, when the balance they
  /// have entered is already without it.
  static LoanView _view(
    LoanRow loan,
    LoanBill? bill,
    List<FixedItemRow> items,
    List<_Extra> extras,
  ) {
    final closedAt = loan.closedAt;
    final closedOn = closedAt == null ? null : _dayOf(closedAt);
    // Once it is paid off, its bill may pay another loan.
    bool isLater(FixedItemRow item, Day day) =>
        closedOn != null && day > closedOn && (item.paidAt ?? 0) > closedAt!;
    final emis = [
      for (final item in items)
        if (item.status == FixedStatus.paid)
          if (item.dueDate ?? _paidOn(item) case final day?
              when day > loan.asOf && !isLater(item, day))
            LoanPayment(
              id: item.id,
              day: day,
              amount: item.actual ?? item.planned,
            ),
    ];
    Day? lastPaid;
    for (final LoanPayment(:day) in emis) {
      if (lastPaid == null || day > lastPaid) lastPaid = day;
    }
    return LoanView(
      loan: loan,
      bill: bill,
      lastPaid: lastPaid,
      steps: loanSteps(
        balance: loan.balance,
        rate: loan.rate,
        payments: [
          ...emis,
          for (final (:payment, :at) in extras)
            if (payment.day > loan.asOf ||
                // Often noted right after the balance, and then not in it.
                (payment.day == loan.asOf && at > loan.balanceAt))
              payment,
        ],
      ),
    );
  }

  static Day? _paidOn(FixedItemRow item) => switch (item.paidAt) {
    final at? => _dayOf(at),
    null => null,
  };

  static Day _dayOf(int at) => Day.of(DateTime.fromMillisecondsSinceEpoch(at));

  /// Every extra payment by loan, without what came back of it.
  Future<Map<String, List<_Extra>>> _extras(Set<String> loanIds) async {
    final rows = await (_db.select(
      _db.entries,
    )..where((e) => e.loanId.isIn(loanIds) & e.deletedAt.isNull())).get();
    final back = <String, int>{};
    for (final row
        in await (_db.select(_db.entries)..where(
              (e) =>
                  e.refersTo.isIn([for (final row in rows) row.id]) &
                  e.deletedAt.isNull(),
            ))
            .get()) {
      back[row.refersTo!] = (back[row.refersTo!] ?? 0) + row.amount;
    }
    final extras = <String, List<_Extra>>{};
    for (final row in rows) {
      if (row.kind != EntryKind.expense) continue;
      (extras[row.loanId!] ??= []).add((
        payment: LoanPayment(
          id: row.id,
          day: row.day,
          amount: row.amount - (back[row.id] ?? 0),
          isExtra: true,
        ),
        at: row.createdAt,
      ));
    }
    return extras;
  }

  /// The moment for a balance that is entered now: after everything extra that
  /// is there already for [day], also when the clock was once ahead.
  Future<int> _nowFor(String loanId, Day day) async => (await _extrasOn(
    loanId,
    day,
  )).fold<int>(nowMillis(), (latest, extra) => max(latest, extra.at));

  Future<List<_Extra>> _extrasOn(String loanId, Day day) async => [
    for (final extra in (await _extras({loanId}))[loanId] ?? <_Extra>[])
      if (extra.payment.day == day) extra,
  ];

  /// Monthly bills since [since] that pay no loan yet, loans first. [loanId]
  /// also gets its own, however old it is. Somebody who types the same bill anew
  /// each month has one for every month, and only the latest ever comes again.
  Future<List<LoanBill>> freeBills({
    required Period since,
    required Day today,
    String? loanId,
  }) => _db.transaction(() async {
    final own = loanId == null ? null : (await _row(loanId))?.seriesId;
    final isRecent = _db.fixedItems.monthId.isBiggerOrEqualValue(since.id);
    final rows =
        await (_db.select(_db.fixedItems).join([
                innerJoin(
                  _db.fixedSeries,
                  _db.fixedSeries.id.equalsExp(_db.fixedItems.seriesId),
                ),
              ])
              ..where(
                _db.fixedItems.deletedAt.isNull() &
                    (own == null
                        ? isRecent
                        : isRecent | _db.fixedItems.seriesId.equals(own)),
              )
              ..orderBy([
                OrderingTerm.asc(_db.fixedItems.monthId),
                OrderingTerm.asc(_db.fixedItems.occurrence),
              ]))
            .get();
    final taken = await _taken(except: loanId);
    final items = <FixedSeriesRow, List<FixedItemRow>>{};
    for (final row in rows) {
      final series = row.readTable(_db.fixedSeries);
      final isOver = series.lastDay != null && series.lastDay! < today;
      if (series.id != own &&
          (taken.contains(series.id) || !series.rhythm.isMonthly || isOver)) {
        continue;
      }
      (items[series] ??= []).add(row.readTable(_db.fixedItems));
    }
    String last(List<FixedItemRow> of) => of
        .map((item) => item.monthId)
        .reduce((a, b) => a.compareTo(b) > 0 ? a : b);
    final latest = <String, String>{};
    for (final of in items.values) {
      final name = nameKey(of.last.name);
      final month = last(of);
      if (month.compareTo(latest[name] ?? '') > 0) latest[name] = month;
    }
    final bills = [
      for (final MapEntry(key: series, :value) in items.entries)
        if (series.id == own || last(value) == latest[nameKey(value.last.name)])
          _billOf(series, value),
    ];
    int rank(LoanBill bill) => bill.categoryId == loanCategory ? 0 : 1;
    return bills..sort((a, b) {
      final byRank = rank(a) - rank(b);
      return byRank != 0 ? byRank : a.name.compareTo(b.name);
    });
  });

  static const loanCategory = 'builtin-loans';

  /// Where money for a loan goes: [loanCategory], or Other when that was
  /// deleted, or else the first one on offer.
  Future<String> _categoryForLoans() async {
    final store = CategoryStore(_db);
    if ((await store.all()).any((c) => c.id == loanCategory)) {
      return loanCategory;
    }
    final offered = [for (final c in await store.offered()) c.id];
    return offered.contains('builtin-other') ? 'builtin-other' : offered.first;
  }

  /// The bills of all loans that are still being paid.
  Future<Set<String>> _taken({String? except}) async => {
    for (final loan in await (_db.select(
      _db.loans,
    )..where((l) => l.deletedAt.isNull() & l.closedAt.isNull())).get())
      if (loan.id != except) ?loan.seriesId,
  };

  Future<LoanRow?> _row(String id) => (_db.select(
    _db.loans,
  )..where((l) => l.id.equals(id) & l.deletedAt.isNull())).getSingleOrNull();

  Future<LoanRow> _expectOpen(String id) async {
    final loan = await _row(id);
    if (loan == null || loan.closedAt != null) {
      throw StateError('No such loan');
    }
    return loan;
  }

  /// The bill for a loan: one that is there, a new one, or none. EMIs of a new
  /// one that were due up to [asOf] are in the balance of that day, so they are
  /// paid. [recordedAt] is now unless one was paid before a balance check of the
  /// day it was due on.
  Future<String?> _billFor({
    required String? seriesId,
    required NewLoanBill? newBill,
    required Day asOf,
    required String name,
    required int payment,
    required int? recordedAt,
    String? loanId,
  }) async {
    if (newBill case final bill?) {
      final ledger = LedgerStore(_db);
      final id = await ledger.addFixed(
        period: bill.period,
        calendar: bill.calendar,
        name: name,
        planned: payment,
        categoryId: await _categoryForLoans(),
        dueDay: bill.dueDay,
      );
      final series = (await ledger.fixedItem(id))!.seriesId;
      for (final item in (await ledger.month(
        bill.period,
        bill.calendar,
      )).fixed) {
        if (item.seriesId != series) continue;
        if (item.dueDate case final due? when due <= asOf) {
          await ledger.markPaid(
            item.id,
            paidAt: await ledger.paidAtOn(
              due,
              monthId: item.monthId,
              recordedAt: recordedAt ?? nowMillis(),
            ),
          );
        }
      }
      return series;
    }
    if (seriesId == null) return null;
    final series = await _series(seriesId);
    final isOwn = loanId != null && (await _row(loanId))?.seriesId == seriesId;
    if (!isOwn &&
        (!series.rhythm.isMonthly ||
            (await _taken(except: loanId)).contains(seriesId))) {
      throw const BillNotFreeException();
    }
    return seriesId;
  }

  Future<FixedSeriesRow> _series(String id) =>
      (_db.select(_db.fixedSeries)..where((s) => s.id.equals(id))).getSingle();

  /// [figure] is what is owed at the end of [asOf].
  Future<String> add({
    required String name,
    required int figure,
    required Day asOf,
    required int rate,
    required int payment,
    int? original,
    String? seriesId,
    NewLoanBill? newBill,
    int? recordedAt,
  }) => _db.transaction(() async {
    final id = _uuid.v4();
    await _db
        .into(_db.loans)
        .insert(
          LoansCompanion.insert(
            id: id,
            name: name,
            balance: figure,
            asOf: asOf,
            rate: rate,
            payment: payment,
            original: Value(original),
            seriesId: Value(
              await _billFor(
                seriesId: seriesId,
                newBill: newBill,
                asOf: asOf,
                name: name,
                payment: payment,
                recordedAt: recordedAt,
              ),
            ),
          ),
        );
    return id;
  });

  /// The bill itself stays as it is, also when the EMI or the name changes.
  Future<void> update(
    String id, {
    required String name,
    required int figure,
    required Day asOf,
    required int rate,
    required int payment,
    required int? original,
    String? seriesId,
    NewLoanBill? newBill,
    int? recordedAt,
  }) => _db.transaction(() async {
    final before = await _row(id);
    if (before == null) throw StateError('No such loan');
    await _write(
      id,
      LoansCompanion(
        name: Value(name),
        balance: Value(figure),
        asOf: Value(asOf),
        // Another name or rate says nothing new about the balance.
        balanceAt: figure == before.balance && asOf == before.asOf
            ? const Value.absent()
            : Value(await _nowFor(id, asOf)),
        rate: Value(rate),
        payment: Value(payment),
        original: Value(original),
        seriesId: Value(
          await _billFor(
            seriesId: seriesId,
            newBill: newBill,
            asOf: asOf,
            name: name,
            payment: payment,
            recordedAt: recordedAt,
            loanId: id,
          ),
        ),
      ),
    );
  });

  /// Takes the figure of the bank for what was owed at the end of [asOf].
  /// Returns the loan as it was, for [undoCorrect].
  Future<LoanRow> correct(
    String id, {
    required int figure,
    required Day asOf,
  }) => _db.transaction(() async {
    final before = await _expectOpen(id);
    await _write(
      id,
      LoansCompanion(
        balance: Value(figure),
        asOf: Value(asOf),
        balanceAt: Value(await _nowFor(id, asOf)),
      ),
    );
    return before;
  });

  Future<void> undoCorrect(LoanRow before) => _write(
    before.id,
    LoansCompanion(
      balance: Value(before.balance),
      asOf: Value(before.asOf),
      balanceAt: Value(before.balanceAt),
    ),
  );

  /// Something paid on top of the EMI: an expense like any other, so it counts
  /// once in its month. Returns its ID.
  Future<String> payExtra(
    String id, {
    required int amount,
    required Day day,
    required MonthCalendar calendar,
    int? recordedAt,
  }) => _db.transaction(() async {
    final loan = await _expectOpen(id);
    // The balance of a later day has it in it already.
    if (day < loan.asOf) throw ArgumentError.value(day, 'day');
    final at = recordedAt ?? max(nowMillis(), loan.balanceAt + 1);
    if (day == loan.asOf && at <= loan.balanceAt) await _countFrom(loan, at);
    final entryId = await LedgerStore(_db).addEntry(
      amount: amount,
      day: day,
      calendar: calendar,
      categoryId: await _categoryForLoans(),
      note: loan.name,
      recordedAt: at,
    );
    await (_db.update(_db.entries)..where((e) => e.id.equals(entryId))).write(
      EntriesCompanion(loanId: Value(id)),
    );
    return entryId;
  });

  /// Moves the moment of the balance to just before [at], when something is noted
  /// after it that was paid before a balance check of that day. What was in the
  /// balance until now is added to it, so that it does not count twice.
  Future<void> _countFrom(LoanRow loan, int at) async {
    final others = [
      for (final extra in await _extrasOn(loan.id, loan.asOf))
        if (extra.at >= at && extra.at <= loan.balanceAt) extra.payment.amount,
    ];
    await _write(
      loan.id,
      LoansCompanion(
        balance: Value(others.fold<int>(loan.balance, (sum, one) => sum + one)),
        balanceAt: Value(at - 1),
      ),
    );
  }

  /// Marks a loan as paid off. Its bill comes no more after [period], or after
  /// the month before when it is not in this one.
  Future<ClosedLoan> close(String id, {required Period period}) =>
      _db.transaction(() async {
        final loan = await _expectOpen(id);
        await _write(id, LoansCompanion(closedAt: Value(nowMillis())));
        final seriesId = loan.seriesId;
        if (seriesId == null) return ClosedLoan._(id, null);
        final isInMonth =
            await (_db.select(_db.fixedItems)
                  ..where(
                    (i) =>
                        i.seriesId.equals(seriesId) &
                        i.monthId.equals(period.id) &
                        // Not what is only kept of it for a later month.
                        i.occurrence.isBiggerThanValue(0) &
                        i.deletedAt.isNull(),
                  )
                  ..limit(1))
                .getSingleOrNull();
        final end = isInMonth == null
            ? period.start.addDays(-1)
            : period.lastDay;
        final series = await _series(seriesId);
        if (series.lastDay != null && series.lastDay! <= end) {
          return ClosedLoan._(id, null);
        }
        return ClosedLoan._(
          id,
          await LedgerStore(_db).setBillEnd(
            seriesId,
            end,
            calendar: await SettingsStore(_db).calendar(),
            today: period.start,
          ),
        );
      });

  /// Takes [close] back. An end that was chosen for the bill since then stays.
  Future<void> undoClose(ClosedLoan closed) => _db.transaction(() async {
    await reopen(closed._id);
    if (closed._end case final end?) await LedgerStore(_db).undoEndBill(end);
  });

  /// Not paid off after all. Its bill may pay another loan by now, or come in
  /// another rhythm, and is then no longer that of this one.
  Future<void> reopen(String id) => _db.transaction(() async {
    final loan = await _row(id);
    if (loan == null) throw StateError('No such loan');
    final isTaken = await _isLost(loan);
    await _write(
      id,
      LoansCompanion(
        closedAt: const Value(null),
        seriesId: isTaken ? const Value(null) : const Value.absent(),
      ),
    );
  });

  /// Its bill and all expenses stay, because that money was paid.
  Future<void> remove(String id) =>
      _write(id, LoansCompanion(deletedAt: Value(nowMillis())));

  /// Takes [remove] back.
  Future<void> restore(String id) => _db.transaction(() async {
    final loan = await (_db.select(
      _db.loans,
    )..where((l) => l.id.equals(id))).getSingle();
    final isTaken = loan.closedAt == null && await _isLost(loan);
    await _write(
      id,
      LoansCompanion(
        deletedAt: const Value(null),
        seriesId: isTaken ? const Value(null) : const Value.absent(),
      ),
    );
  });

  /// Whether the bill of a loan can no longer pay it.
  Future<bool> _isLost(LoanRow loan) async => switch (loan.seriesId) {
    final id? =>
      !(await _series(id)).rhythm.isMonthly ||
          (await _taken(except: loan.id)).contains(id),
    null => false,
  };

  Future<void> _write(String id, LoansCompanion change) =>
      (_db.update(_db.loans)..where((l) => l.id.equals(id))).write(
        change.copyWith(updatedAt: Value(nowMillis())),
      );
}
