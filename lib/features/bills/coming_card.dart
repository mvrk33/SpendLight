import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/ledger_store.dart';
import '../../domain/calendar.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/month_hints.dart';
import '../../state/providers.dart';
import '../../ui/cards.dart';
import '../../ui/money_text.dart';
import '../../ui/palette.dart';
import '../../ui/text_styles.dart';

/// What is still to pay in one sentence, and two weeks with a dot on each day
/// that has a payment.
class ComingCard extends ConsumerWidget {
  const ComingCard({required this.data, super.key});

  final MonthData data;

  static const _days = 14;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final format = ref.watch(moneyFormatProvider);
    final today = ref.watch(todayProvider);
    final open = [
      for (final item in data.fixed)
        if (item.status == FixedStatus.open) item,
    ];
    final amount = format(open.fold(0, (sum, item) => sum + item.planned));
    final end = today.addDays(_days);
    final due = {
      for (final item in open) ?item.dueDate,
      // The next month has no bills of its own yet.
      if (data.period.end < end)
        for (final bill
            in ref.watch(copySourcesProvider(data.period)).value ?? const [])
          for (
            Day? day = bill.nextFrom(data.period.end);
            day != null && day < end;
            day = bill.nextFrom(day.addDays(1))
          )
            day,
    };
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Semantics(
            liveRegion: true,
            child: MoneyText(
              open.isEmpty
                  ? texts.comingNone
                  : texts.comingSum(open.length, amount),
              style: styles.section,
            ),
          ),
          // The list below says every day in words.
          ExcludeSemantics(
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.4,
              child: Column(
                children: [
                  for (final week in const [0, 7])
                    Row(
                      children: [
                        for (var i = week; i < week + 7; i++)
                          Expanded(
                            child: _DayCell(
                              today.addDays(i),
                              hasName: week == 0,
                              isToday: i == 0,
                              isDue: due.contains(today.addDays(i)),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell(
    this.day, {
    required this.hasName,
    required this.isToday,
    required this.isDue,
  });

  final Day day;

  /// The letter of the weekday above it, on the first row.
  final bool hasName;
  final bool isToday;
  final bool isDue;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final styles = TextStyles.of(context);
    final words = MaterialLocalizations.of(context);
    return Column(
      children: [
        if (hasName)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              words.narrowWeekdays[day.weekday % 7],
              style: styles.rowDetail,
            ),
          ),
        Container(
          constraints: const BoxConstraints(minWidth: 38, minHeight: 42),
          padding: const EdgeInsets.fromLTRB(4, 6, 4, 5),
          decoration: isToday
              ? BoxDecoration(
                  color: palette.chosen,
                  borderRadius: BorderRadius.circular(13),
                )
              : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 3,
            children: [
              Text(
                words.formatDecimal(day.day),
                style: styles.body.copyWith(
                  fontWeight: isDue || isToday ? FontWeight.w700 : null,
                  color: isToday ? palette.onChosen : null,
                ),
              ),
              SizedBox.square(
                dimension: 6,
                child: isDue
                    ? DecoratedBox(
                        decoration: BoxDecoration(
                          color: isToday ? palette.onChosen : palette.want,
                          shape: BoxShape.circle,
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
