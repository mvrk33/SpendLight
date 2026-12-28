/// Works out what copying fixed expenses into another month would do, before
/// anything is saved.
library;

import 'bill_rhythm.dart';
import 'calendar.dart';
import 'models.dart';

/// When a fixed expense has to be paid in [period]: once for each date, a single
/// null when it has no due day, and nothing after its last day. Without a
/// [rhythm] it comes every month on [dueDay].
List<Day?> paymentsIn(
  Period period, {
  required MonthCalendar calendar,
  int? dueDay,
  BillRhythm? rhythm,
  Day? lastDay,
}) {
  final comes = rhythm ?? BillRhythm.monthly(dueDay);
  if (comes.isOrdinary && comes.dueDay == null) {
    return [if (lastDay == null || period.start <= lastDay) null];
  }
  return [
    for (final date in comes.datesIn(period, calendar))
      if (lastDay == null || date <= lastDay) date,
  ];
}

/// One fixed expense in the month being copied from, or one with a rhythm of its
/// own as it was last, whichever month that was in.
final class CopySource {
  const CopySource({
    required this.seriesId,
    required this.name,
    required this.planned,
    required this.categoryId,
    this.actual,
    this.dueDay,
    this._rhythm,
    this.lastDay,
    this.reminder = BillReminder.toPay,
  });

  final String seriesId;
  final String name;
  final int planned;
  final String categoryId;

  /// What was paid, when it was paid.
  final int? actual;
  final int? dueDay;

  /// Nothing is due after this day, for loans that end.
  final Day? lastDay;
  final BillReminder reminder;
  final BillRhythm? _rhythm;

  /// Every month on [dueDay], unless it has a rhythm of its own.
  BillRhythm get rhythm => _rhythm ?? BillRhythm.monthly(dueDay);

  /// Once a month, whatever day it is counted from.
  bool get isMonthly => rhythm.repeat == BillRepeat.month && rhythm.every == 1;

  /// The first payment on [day] or after it. Null when it has ended by then, or
  /// has no due day.
  Day? nextFrom(Day day) {
    final next = rhythm.nextFrom(day);
    final last = lastDay;
    return next == null || (last != null && next > last) ? null : next;
  }

  /// Whether nothing is due on [day] or later.
  bool isOver(Day day) => switch (lastDay) {
    null => false,
    final last => last < day || (!rhythm.isOrdinary && nextFrom(day) == null),
  };
}

enum CopyState {
  /// Can be copied, and is ticked to begin with.
  ready,

  /// The month already has it. Copying again must add nothing.
  alreadyAdded,

  /// It comes again, but not in this month. That is nothing to worry about.
  notDue,

  /// Its last payment has been made.
  ended,
}

final class CopyRow {
  const CopyRow({
    required this.source,
    required this.state,
    required this.dueDates,
  });

  final CopySource source;
  final CopyState state;

  /// One new item for each. Four or five for a weekly bill. For a monthly one
  /// almost always one, and two only in a longer month after the start day was
  /// changed. Null means no due day.
  final List<Day?> dueDates;

  /// Offered as a one-tap change. The plan itself never changes silently, so
  /// one unusual bill does not become the new normal.
  int? get differentActual =>
      source.actual == null || source.actual == source.planned
      ? null
      : source.actual;
}

final class CopyPlan {
  const CopyPlan(this.rows);

  /// [existing] holds the series already in the target month.
  factory CopyPlan.of({
    required List<CopySource> from,
    required Period to,
    required MonthCalendar calendar,
    required Set<String> existing,
  }) {
    final rows = <CopyRow>[];
    final seen = <String>{};
    for (final source in from) {
      // A bill can be in the source month twice. How often it falls in the
      // target depends only on its due day there.
      if (!seen.add(source.seriesId)) continue;
      final dates = paymentsIn(
        to,
        calendar: calendar,
        rhythm: source.rhythm,
        lastDay: source.lastDay,
      );
      rows.add(
        CopyRow(
          source: source,
          state: existing.contains(source.seriesId)
              ? CopyState.alreadyAdded
              : dates.isNotEmpty
              ? CopyState.ready
              : source.lastDay != null &&
                    (source.rhythm.isOrdinary || source.isOver(to.start))
              ? CopyState.ended
              : CopyState.notDue,
          dueDates: dates,
        ),
      );
    }
    // Those of one month stand in order already. One that comes from elsewhere
    // takes its place among them.
    if (rows.any((row) => !row.source.rhythm.isOrdinary)) _sortByDate(rows);
    return CopyPlan(rows);
  }

  /// By the first date, and those without one last. Otherwise as they were.
  static void _sortByDate(List<CopyRow> rows) {
    final places = {for (final (index, row) in rows.indexed) row: index};
    rows.sort((a, b) {
      final (dayA, dayB) = (a.dueDates.firstOrNull, b.dueDates.firstOrNull);
      final byDay = dayA == null || dayB == null
          ? (dayA == null ? 1 : 0) - (dayB == null ? 1 : 0)
          : dayA.compareTo(dayB);
      return byDay != 0 ? byDay : places[a]!.compareTo(places[b]!);
    });
  }

  final List<CopyRow> rows;

  Iterable<CopyRow> get ready => rows.where((r) => r.state == CopyState.ready);

  Iterable<CopyRow> get ended => rows.where((r) => r.state == CopyState.ended);

  /// Monthly money that is free again because these have ended. What did not
  /// come once a month cannot say how much that is.
  int get freed => ended
      .where((r) => r.source.isMonthly)
      .fold(0, (sum, r) => sum + r.source.planned);
}

/// A payment of a bill in a month that is there already.
typedef SavedPayment = ({String id, Day? dueDate, bool isOpen});

/// What another rhythm makes of a bill in a month that is there already. Only
/// what is still open changes: nothing that was paid or skipped.
final class RhythmChange {
  const RhythmChange._({
    required this.moved,
    required this.added,
    required this.removed,
  });

  /// [dates] are the new ones in that month. Open payments before [from] are
  /// still owed and stay as well: the change begins there.
  ///
  /// Someone who changes a payment that [isSettled] to a monthly bill has paid
  /// for this month. Any other rhythm says itself when it comes next.
  factory RhythmChange.of(
    List<SavedPayment> saved, {
    required List<Day?> dates,
    required bool isMonthly,
    Day? from,
    bool isSettled = true,
  }) {
    bool stays(SavedPayment payment) => switch (payment.dueDate) {
      _ when !payment.isOpen => true,
      final due? when from != null => due < from,
      _ => false,
    };
    final kept = saved.where(stays).toList();
    final open = saved.where((payment) => !stays(payment)).toList()
      ..sort((a, b) {
        final (dueA, dueB) = (a.dueDate, b.dueDate);
        return dueA == null || dueB == null ? 0 : dueA.compareTo(dueB);
      });
    final keptDays = {for (final payment in kept) payment.dueDate};
    final wanted = !isMonthly
        ? dates.where((date) => !keptDays.contains(date)).toList()
        : isSettled
        ? dates.skip(kept.length).toList()
        : [
            for (final date in dates)
              if (!keptDays.contains(date) &&
                  (date == null ||
                      from == null ||
                      kept.isEmpty ||
                      date >= from))
                date,
          ];
    return RhythmChange._(
      moved: {
        for (final (index, payment) in open.indexed)
          if (index < wanted.length) payment.id: wanted[index],
      },
      added: wanted.skip(open.length).toList(),
      removed: [for (final payment in open.skip(wanted.length)) payment.id],
    );
  }

  /// Open payments with their new days.
  final Map<String, Day?> moved;

  /// Days that need a payment more.
  final List<Day?> added;

  /// Open payments that are not due any more.
  final List<String> removed;
}
