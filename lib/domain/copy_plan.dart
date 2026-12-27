/// Works out what copying fixed expenses into another month would do, before
/// anything is saved.
library;

import 'calendar.dart';

/// One fixed expense in the month being copied from.
final class CopySource {
  const CopySource({
    required this.seriesId,
    required this.name,
    required this.planned,
    required this.categoryId,
    this.actual,
    this.dueDay,
    this.lastMonth,
  });

  final String seriesId;
  final String name;
  final int planned;
  final String categoryId;

  /// What was paid, when it was paid.
  final int? actual;
  final int? dueDay;

  /// `YYYY-MM` of the last month it is due in, for loans that end.
  final String? lastMonth;
}

enum CopyState {
  /// Can be copied, and is ticked to begin with.
  ready,

  /// The month already has it. Copying again must add nothing.
  alreadyAdded,

  /// Its last payment month has passed.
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
    required StartDay startDay,
    required Set<String> existing,
  }) {
    final rows = <CopyRow>[];
    final seen = <String>{};
    for (final source in from) {
      // A bill can be in the source month twice. How often it falls in the
      // target depends only on its due day there.
      if (!seen.add(source.seriesId)) continue;
      final lastMonth = source.lastMonth;
      rows.add(
        CopyRow(
          source: source,
          state: existing.contains(source.seriesId)
              ? CopyState.alreadyAdded
              : lastMonth != null && to.id.compareTo(lastMonth) > 0
              ? CopyState.ended
              : CopyState.ready,
          dueDates: source.dueDay == null
              ? const [null]
              : dueDatesIn(to, source.dueDay!, startDay),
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
