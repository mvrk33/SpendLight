import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/calendar.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../ui/dates.dart';
import '../../ui/sheet.dart';
import 'settings_screen.dart';

/// Changes the day months start on, after showing what that does.
class MonthStartSheet extends ConsumerStatefulWidget {
  const MonthStartSheet({super.key});

  @override
  ConsumerState<MonthStartSheet> createState() => _MonthStartSheetState();
}

class _MonthStartSheetState extends ConsumerState<MonthStartSheet> {
  StartDay? _chosen;
  var _blocked = false;

  Future<void> _save(MonthCalendar changed) async {
    final store = ref.read(ledgerStoreProvider);
    final calendar = await ref.read(calendarProvider.future);
    final today = ref.read(todayProvider);
    if (await store.hasMonthsAfter(calendar.containing(today))) {
      if (mounted) setState(() => _blocked = true);
      return;
    }
    await store.resizeMonth(changed.containing(today));
    await ref.read(settingsStoreProvider).setCalendar(changed);
    ref.read(monthOffsetProvider.notifier).toCurrent();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final calendar = ref.watch(calendarProvider).value;
    if (calendar == null) return const SizedBox(height: 200);
    final today = ref.watch(todayProvider);
    final chosen = _chosen ?? calendar.current;
    final changed = calendar.changedTo(chosen, today);
    final now = changed.containing(today);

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
            onChanged: (day) => setState(() {
              _chosen = day;
              _blocked = false;
            }),
          ),
          Text(
            texts.monthStartPreview(
              monthName(context, now),
              shortDate(context, now.start),
              shortDate(context, now.lastDay),
            ),
            style: styles.bodyLarge,
          ),
          if (_blocked)
            Text(
              texts.monthStartBlocked,
              style: styles.bodyLarge!.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          FilledButton(
            onPressed: chosen == calendar.current && !_blocked
                ? null
                : () => _save(changed),
            child: Text(texts.save),
          ),
        ],
      ),
    );
  }
}
