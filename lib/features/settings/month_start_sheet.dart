import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/ledger_store.dart';
import '../../domain/calendar.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../ui/dates.dart';
import '../../ui/sheet.dart';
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
    final styles = Theme.of(context).textTheme;
    final format = ref.watch(moneyFormatProvider);
    final calendar = ref.watch(calendarProvider).value;
    if (calendar == null) return const SizedBox(height: 200);
    final chosen = _chosen ?? calendar.current;
    final effect = _effect;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          SheetTitle(texts.monthStart),
          Text(texts.monthStartHint, style: styles.bodyMedium),
          DropdownButtonFormField<StartDay>(
            initialValue: chosen,
            isExpanded: true,
            style: Theme.of(context).textTheme.bodyLarge,
            decoration: InputDecoration(labelText: texts.monthStart),
            items: [
              for (var day = 1; day <= 28; day++)
                DropdownMenuItem(
                  value: StartDay(day),
                  child: Text(startDayName(texts, StartDay(day))),
                ),
              DropdownMenuItem(
                value: StartDay.last,
                child: Text(startDayName(texts, StartDay.last)),
              ),
            ],
            onChanged: (day) => _choose(day!),
          ),
          if (effect is StartDayAllowed && chosen != calendar.current) ...[
            Text(
              texts.monthStartPreview(
                monthName(context, effect.month),
                shortDate(context, effect.month.start),
                shortDate(context, effect.month.lastDay),
              ),
              style: styles.bodyLarge,
            ),
            if (effect.extra.isNotEmpty) ...[
              Text(texts.extraPayments, style: styles.bodyLarge),
              for (final payment in effect.extra)
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${payment.name}, ${shortDate(context, payment.date)}',
                        style: styles.bodyLarge,
                      ),
                    ),
                    Text(format(payment.amount), style: styles.bodyLarge),
                  ],
                ),
            ],
          ],
          if (effect is StartDayBlocked)
            Text(
              switch (effect.problem) {
                StartDayProblem.alreadyChanging => texts.monthStartWait(
                  shortDate(context, effect.from!),
                ),
                StartDayProblem.laterMonthInUse => texts.monthStartBlocked,
                StartDayProblem.laterDaysInUse => texts.monthStartLaterDays,
              },
              style: styles.bodyLarge!.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            )
          else
            saveError,
          FilledButton(
            onPressed:
                chosen == calendar.current ||
                    effect is! StartDayAllowed ||
                    isSaving
                ? null
                : () => saveOnce(() => _save(chosen)),
            child: Text(texts.save),
          ),
        ],
      ),
    );
  }
}
