import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/ledger_store.dart';
import '../../domain/calendar.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/dates.dart';
import '../../ui/list_row.dart';
import '../../ui/palette.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';
import '../../ui/balanced_text.dart';
import '../../ui/day_grid.dart';

/// Changes the day months start on, after showing everything that does.
class MonthStartSheet extends ConsumerStatefulWidget {
  const MonthStartSheet({super.key});

  @override
  ConsumerState<MonthStartSheet> createState() => _MonthStartSheetState();
}

class _MonthStartSheetState extends ConsumerState<MonthStartSheet>
    with SavesOnce {
  late final _today = ref.read(todayProvider);
  StartDay? _chosen;
  StartDayChange? _effect;

  Future<void> _choose(StartDay day) async {
    setState(() {
      _chosen = day;
      _effect = null;
    });
    final calendar = await ref.read(settingsStoreProvider).calendar();
    final effect = await ref
        .read(ledgerStoreProvider)
        .planStartDay(day, calendar: calendar, today: _today);
    if (mounted && _chosen == day) setState(() => _effect = effect);
  }

  Future<void> _save(StartDay day) async {
    final months = ref.read(monthOffsetProvider.notifier);
    final insights = ref.read(insightsOffsetProvider.notifier);
    final result = await ref
        .read(ledgerStoreProvider)
        .changeStartDay(
          day,
          calendar: await ref.read(settingsStoreProvider).calendar(),
          today: _today,
        );
    if (result is StartDayBlocked) {
      if (mounted) setState(() => _effect = result);
      throw StateError('blocked');
    }
    months.toCurrent();
    insights.show(0);
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final format = ref.watch(moneyFormatProvider);
    final calendar = ref.watch(calendarProvider).value;
    if (calendar == null) return const SizedBox(height: 200);
    final chosen = _chosen ?? calendar.current;
    final effect = _effect;

    return SheetBody(
      title: texts.monthStart,
      problem: effect is StartDayBlocked ? null : saveError,
      button: MainButton(
        texts.save,
        onPressed:
            chosen == calendar.current || effect is! StartDayAllowed || isSaving
            ? null
            : () => saveOnce(() => _save(chosen)),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Balanced(
            child: Text(
              texts.monthStartHint,
              textAlign: TextAlign.center,
              style: styles.bodySoft,
            ),
          ),
        ),
        DayGrid(
          days: 28,
          chosen: chosen.isLast ? null : chosen.day,
          other: texts.monthStartLast,
          onChosen: (day) =>
              _choose(day == null ? StartDay.last : StartDay(day)),
        ),
        if (effect is StartDayAllowed && chosen != calendar.current) ...[
          Semantics(
            liveRegion: true,
            child: Balanced(
              child: Text(
                texts.monthStartPreview(
                  monthName(context, effect.month),
                  shortDate(context, effect.month.start),
                  shortDate(context, effect.month.lastDay),
                ),
                style: styles.body,
              ),
            ),
          ),
          if (effect.extra.isNotEmpty) ...[
            Text(texts.extraPayments, style: styles.bodySoft),
            GroupedList(
              margin: EdgeInsets.zero,
              lineStart: 17,
              children: [
                for (final payment in effect.extra)
                  ListRow(
                    title: payment.name,
                    details: shortDate(context, payment.date),
                    amount: format(payment.amount),
                    padding: const EdgeInsets.symmetric(horizontal: 17),
                  ),
              ],
            ),
          ],
        ],
        if (effect is StartDayBlocked)
          Semantics(
            liveRegion: true,
            child: Text(switch (effect.problem) {
              StartDayProblem.alreadyChanging => texts.monthStartWait(
                shortDate(context, effect.from!),
              ),
              StartDayProblem.laterMonthInUse => texts.monthStartBlocked,
              StartDayProblem.laterDaysInUse => texts.monthStartLaterDays,
            }, style: styles.body.copyWith(color: Palette.of(context).over)),
          ),
      ],
    );
  }
}
