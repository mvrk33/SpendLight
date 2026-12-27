import 'dart:math' as math;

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
import 'settings_screen.dart';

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
          child: Text(
            texts.monthStartHint,
            textAlign: TextAlign.center,
            style: styles.bodySoft,
          ),
        ),
        _Days(chosen: chosen, onChosen: _choose),
        if (effect is StartDayAllowed && chosen != calendar.current) ...[
          Semantics(
            liveRegion: true,
            child: Text(
              texts.monthStartPreview(
                monthName(context, effect.month),
                shortDate(context, effect.month.start),
                shortDate(context, effect.month.lastDay),
              ),
              style: styles.body,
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
          )
        else
          saveError,
      ],
    );
  }
}

/// The days a month can start on, as in a calendar without weekdays.
class _Days extends StatelessWidget {
  const _Days({required this.chosen, required this.onChosen});

  final StartDay chosen;
  final ValueChanged<StartDay> onChosen;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, size) {
      // Never smaller than a finger.
      final columns = (size.maxWidth / 48).floor().clamp(1, 7);
      final width = math.min(size.maxWidth / columns, 56.0) - 0.01;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Align(
            child: SizedBox(
              width: width * columns + 0.05,
              child: Wrap(
                children: [
                  for (var day = 1; day <= 28; day++)
                    SizedBox(width: width, child: _day(context, StartDay(day))),
                ],
              ),
            ),
          ),
          _day(context, StartDay.last),
        ],
      );
    },
  );

  Widget _day(BuildContext context, StartDay day) {
    final texts = Texts.of(context);
    final palette = Palette.of(context);
    final isChosen = day == chosen;
    final style = TextStyles.of(context).rowTitle.copyWith(
      color: isChosen ? palette.onChosen : palette.ink,
      fontWeight: isChosen ? FontWeight.w600 : FontWeight.w500,
    );
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: isChosen,
      label: startDayName(texts, day),
      excludeSemantics: true,
      onTap: () => onChosen(day),
      child: InkWell(
        onTap: () => onChosen(day),
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Container(
            constraints: const BoxConstraints(minHeight: 42),
            alignment: Alignment.center,
            decoration: ShapeDecoration(
              color: isChosen
                  ? palette.chosen
                  : day.isLast
                  ? palette.field
                  : null,
              shape: const StadiumBorder(),
            ),
            child: day.isLast
                ? Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    child: Text(
                      texts.monthStartLast,
                      textAlign: TextAlign.center,
                      style: style,
                    ),
                  )
                // Two digits always fit, also when all text is large.
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('${day.day}', style: style),
                  ),
          ),
        ),
      ),
    );
  }
}
