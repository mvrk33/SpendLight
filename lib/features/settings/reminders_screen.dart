import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/reminder_plan.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../state/reminders.dart';
import '../../ui/dates.dart';
import '../../ui/palette.dart';

/// Everything about bill reminders on one page, so that turning them on brings
/// no surprise.
class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final stored = ref.watch(reminderSettingsProvider);
    if (!stored.hasValue) {
      return Scaffold(appBar: AppBar(title: Text(texts.reminders)));
    }
    final settings = stored.value ?? const ReminderSettings();
    final status = ref.watch(reminderStatusProvider).value;
    final today = ref.watch(todayProvider);
    final input = ref.watch(reminderInputProvider).value;
    final store = ref.read(settingsStoreProvider);
    final scheduler = ref.read(reminderSchedulerProvider);
    final time = TimeOfDay(
      hour: settings.minuteOfDay ~/ 60,
      minute: settings.minuteOfDay % 60,
    ).format(context);

    Future<void> turn(bool on) async {
      await store.setReminders(settings.change(isOn: on));
      if (!on) return;
      await scheduler.ask();
      ref.invalidate(reminderStatusProvider);
    }

    final now = DateTime.now();
    final isPast = settings.minuteOfDay <= now.hour * 60 + now.minute;
    final next = input
        ?.plan(settings, today)
        .where((r) => r.day > today || (r.day == today && !isPast))
        .where((r) => !r.isLast)
        .firstOrNull;
    final withoutDay = {
      for (final bill in input?.months.first.bills ?? const <ReminderBill>[])
        if (bill.dueDate == null) bill.seriesId,
    }.length;

    return Scaffold(
      appBar: AppBar(title: Text(texts.reminders)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          SwitchListTile(
            value: settings.isOn,
            onChanged: turn,
            title: Text(texts.remindersTurnOn, style: styles.bodyLarge),
            subtitle: Text(texts.remindersHint, style: styles.labelMedium),
          ),
          if (settings.isOn) ...[
            if (status != null && !status.allowed)
              _Problem(
                text: texts.remindersBlocked,
                button: texts.openPhoneSettings,
                onPressed: scheduler.openSettings,
              )
            else if (status != null && status.stopped)
              _Problem(
                text: texts.remindersStopped,
                button: texts.openPhoneSettings,
                onPressed: () => scheduler.openSettings(ofApp: true),
              )
            else if (input != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Text(
                  next == null
                      ? texts.reminderNone
                      : texts.reminderNext(shortDate(context, next.day), time),
                  style: styles.bodyLarge,
                ),
              ),
            if (withoutDay > 0)
              ListTile(
                onTap: () {
                  // These are the bills of the month in progress.
                  ref.read(monthOffsetProvider.notifier).toCurrent();
                  context.push('/bills');
                },
                title: Text(
                  texts.remindersNoDay(withoutDay),
                  style: styles.bodyLarge,
                ),
                trailing: const Icon(Icons.chevron_right),
              ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(texts.remindersWhen, style: styles.titleMedium),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final days in ReminderSettings.choices)
                    FilterChip(
                      label: Text(
                        days == 0 ? texts.onTheDay : texts.daysBefore(days),
                      ),
                      selected: settings.daysBefore.contains(days),
                      onSelected: (isChosen) {
                        final chosen = {...settings.daysBefore};
                        isChosen ? chosen.add(days) : chosen.remove(days);
                        // Without any there would be no reminders at all.
                        if (chosen.isEmpty) return;
                        store.setReminders(settings.change(daysBefore: chosen));
                      },
                    ),
                ],
              ),
            ),
            ListTile(
              onTap: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay(
                    hour: settings.minuteOfDay ~/ 60,
                    minute: settings.minuteOfDay % 60,
                  ),
                );
                if (picked == null) return;
                await store.setReminders(
                  settings.change(
                    minuteOfDay: picked.hour * 60 + picked.minute,
                  ),
                );
              },
              title: Text(texts.remindersTime(time), style: styles.bodyLarge),
              subtitle: Text(
                texts.remindersTimeHint,
                style: styles.labelMedium,
              ),
              trailing: const Icon(Icons.chevron_right),
            ),
            SwitchListTile(
              value: settings.newMonth,
              onChanged: (on) =>
                  store.setReminders(settings.change(newMonth: on)),
              title: Text(texts.remindersNewMonth, style: styles.bodyLarge),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Text(texts.remindersShow, style: styles.titleMedium),
            ),
            RadioGroup<ReminderDetail>(
              groupValue: settings.detail,
              onChanged: (detail) =>
                  store.setReminders(settings.change(detail: detail)),
              child: Column(
                children: [
                  for (final (detail, name) in [
                    (ReminderDetail.count, texts.remindersCount),
                    (ReminderDetail.names, texts.remindersNames),
                    (ReminderDetail.amounts, texts.remindersAmounts),
                  ])
                    RadioListTile(
                      value: detail,
                      title: Text(name, style: styles.bodyLarge),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(
                settings.detail == ReminderDetail.count
                    ? texts.remindersCountNote
                    : texts.remindersNamesNote,
                style: styles.bodyMedium,
              ),
            ),
            const Divider(),
            ExpansionTile(
              shape: const Border(),
              title: Text(texts.remindersMissing, style: styles.bodyLarge),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(texts.remindersMissingBody, style: styles.bodyMedium),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton(
                      onPressed: () => scheduler.openSettings(ofApp: true),
                      child: Text(texts.openPhoneSettings),
                    ),
                    if (status?.allowed ?? false)
                      TextButton(
                        onPressed: () async {
                          final messenger = ScaffoldMessenger.of(context);
                          await scheduler.test(
                            title: texts.reminderTestTitle,
                            text: texts.reminderTestBody,
                            channel: texts.reminders,
                          );
                          messenger
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(content: Text(texts.reminderTestSent)),
                            );
                        },
                        child: Text(texts.reminderTest),
                      ),
                  ],
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Problem extends StatelessWidget {
  const _Problem({
    required this.text,
    required this.button,
    required this.onPressed,
  });

  final String text;
  final String button;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          text,
          style: Theme.of(context).textTheme.bodyLarge!
              .copyWith(color: Palette.of(context).over),
        ),
        TextButton(onPressed: onPressed, child: Text(button)),
      ],
    ),
  );
}
