/// Works out what copying fixed expenses into another month would do, before
/// anything is saved.
library;

import 'calendar.dart';
import 'models.dart';

/// When a fixed expense has to be paid in [period]: once for each date, a single
/// null when it has no due day, and nothing after its last day.
List<Day?> paymentsIn(
  Period period, {
  required MonthCalendar calendar,
  int? dueDay,
  Day? lastDay,
}) => dueDay == null
    ? [if (lastDay == null || period.start <= lastDay) null]
    : [
        for (final date in calendar.dueDatesIn(period, dueDay))
          if (lastDay == null || date <= lastDay) date,
      ];

/// One fixed expense in the month being copied from.
final class CopySource {
  const CopySource({
    required this.seriesId,
    required this.name,
    required this.planned,
    required this.categoryId,
    this.actual,
    this.dueDay,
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
}

enum CopyState {
  /// Can be copied, and is ticked to begin with.
  ready,

  /// The month already has it. Copying again must add nothing.
  alreadyAdded,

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

  /// One new item for each. Almost always one, and two only in a longer month
  /// after the start day was changed. Null means no due day.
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
        dueDay: source.dueDay,
        lastDay: source.lastDay,
      );
      rows.add(
        CopyRow(
          source: source,
          state: existing.contains(source.seriesId)
              ? CopyState.alreadyAdded
              : dates.isEmpty
              ? CopyState.ended
              : CopyState.ready,
          dueDates: dates,
        ),
      );
    }
    return CopyPlan(rows);
  }

  final List<CopyRow> rows;

  Iterable<CopyRow> get ready => rows.where((r) => r.state == CopyState.ready);

  /// Monthly money that is free again because these have ended.
  int get freed => rows
      .where((r) => r.state == CopyState.ended)
      .fold(0, (sum, r) => sum + r.source.planned);
}
