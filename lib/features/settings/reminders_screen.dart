import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/settings_store.dart';
import '../../domain/reminder_plan.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../state/reminders.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/chip_label.dart';
import '../../ui/dates.dart';
import '../../ui/empty_state.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/list_row.dart';
import '../../ui/money_text.dart';
import '../../ui/money_tint.dart';
import '../../ui/palette.dart';
import '../../ui/section_header.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';
import 'choice.dart';
import '../../ui/balanced_text.dart';

/// Everything about bill reminders on one page, so that turning them on brings
/// no surprise.
class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final stored = ref.watch(reminderSettingsProvider);
    if (!stored.hasValue) {
      return HeroPage(title: texts.reminders, slivers: const []);
    }
    final settings = stored.value ?? const ReminderSettings();
    final status = ref.watch(reminderStatusProvider).value;
    final today = ref.watch(todayProvider);
    final input = ref.watch(reminderInputProvider).value;
    final store = ref.read(settingsStoreProvider);
    final scheduler = ref.read(reminderSchedulerProvider);
    final time = timeName(
      context,
      hour: settings.minuteOfDay ~/ 60,
      minute: settings.minuteOfDay % 60,
    );

    Future<void> turn(bool on) async {
      // The page may be gone before the phone has been answered.
      final container = ProviderScope.containerOf(context, listen: false);
      await store.setReminders(settings.change(isOn: on));
      if (!on) return;
      await scheduler.ask();
      container.invalidate(reminderStatusProvider);
    }

    final now = ref.watch(clockProvider)();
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

    final areOn = settings.isOn && (status?.allowed ?? true);

    return HeroPage(
      title: texts.reminders,
      space: 24,
      hero: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          GroupedList(
            children: [
              SwitchRow(
                icon: AppIcon.bell,
                title: texts.remindersTurnOn,
                details: texts.remindersHint,
                isOn: settings.isOn,
                onChanged: turn,
              ),
            ],
          ),
          if (areOn && !(status?.stopped ?? false) && input != null)
            _Next(reminder: next, detail: settings.detail, time: time),
        ],
      ),
      slivers: [
        SliverList.list(
          children: [
            const SizedBox(height: 18),
            if (!settings.isOn)
              EmptyState(
                icon: AppIcon.bell,
                title: texts.remindersOffTitle,
                body: texts.remindersOffBody,
              )
            else ...[
              if (status != null && !status.allowed)
                _Problem(
                  text: texts.remindersBlocked,
                  onPressed: scheduler.openSettings,
                )
              else if (status != null && status.stopped)
                _Problem(
                  text: texts.remindersStopped,
                  onPressed: () => scheduler.openSettings(ofApp: true),
                ),
              if (withoutDay > 0) ...[
                GroupedList(
                  children: [
                    SettingRow(
                      icon: AppIcon.calendar,
                      title: texts.remindersNoDay(withoutDay),
                      onTap: () {
                        // These are the bills of the month in progress.
                        ref.read(monthOffsetProvider.notifier).toCurrent();
                        context.push('/bills');
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 6),
              ],
              ..._choices(
                context,
                settings,
                store,
                time,
                isHidden: ref.watch(hideAmountsProvider).value ?? false,
              ),
              const SizedBox(height: 14),
              _Missing(canTest: status?.allowed ?? false),
            ],
          ],
        ),
      ],
    );
  }

  List<Widget> _choices(
    BuildContext context,
    ReminderSettings settings,
    SettingsStore store,
    String time, {
    required bool isHidden,
  }) {
    final texts = Texts.of(context);
    return [
      GroupTitle(texts.remindersWhen),
      SurfaceCard(
        radius: Radii.list,
        padding: const EdgeInsets.fromLTRB(15, 8, 15, 8),
        child: Wrap(
          spacing: 8,
          // Large ones have no room of their own around them.
          runSpacing: hasLargeText(context) ? 8 : 0,
          children: [
            for (final days in ReminderSettings.choices)
              FilterChip(
                label: ChipLabel(
                  days == 0 ? texts.onTheDay : texts.daysShort(days),
                  semanticsLabel: days == 0 ? null : texts.daysBefore(days),
                ),
                // The fill says it, and the chips keep their width.
                showCheckmark: false,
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
      const SizedBox(height: 12),
      GroupedList(
        lineStart: GroupedList.settingLine,
        children: [
          SettingRow(
            icon: AppIcon.history,
            title: texts.remindersTime(time),
            details: texts.remindersTimeHint,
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
                settings.change(minuteOfDay: picked.hour * 60 + picked.minute),
              );
            },
          ),
          SwitchRow(
            icon: AppIcon.repeat,
            title: texts.remindersNewMonth,
            isOn: settings.newMonth,
            onChanged: (on) =>
                store.setReminders(settings.change(newMonth: on)),
          ),
        ],
      ),
      GroupTitle(texts.remindersShow),
      GroupedList(
        lineStart: 53,
        children: [
          for (final (detail, name) in [
            (ReminderDetail.count, texts.remindersCount),
            (ReminderDetail.names, texts.remindersNames),
            (ReminderDetail.amounts, texts.remindersAmounts),
          ])
            ChoiceRow(
              name: name,
              isChosen: settings.detail == detail,
              onTap: () => store.setReminders(settings.change(detail: detail)),
            ),
        ],
      ),
      for (final text in [
        if (isHidden && settings.detail == ReminderDetail.amounts)
          texts.remindersAppHides,
        settings.detail == ReminderDetail.count
            ? texts.remindersCountNote
            : texts.remindersNamesNote,
      ])
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
          child: Balanced(
            child: Text(text, style: TextStyles.of(context).rowDetail),
          ),
        ),
    ];
  }
}

/// The next reminder the way the phone will show it, so that nobody has to
/// guess what others may see.
class _Next extends ConsumerWidget {
  const _Next({
    required this.reminder,
    required this.detail,
    required this.time,
  });

  /// Null when there is nothing to remind of.
  final PlannedReminder? reminder;
  final ReminderDetail detail;
  final String time;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final reminder = this.reminder;
    final calendar = ref.watch(calendarProvider).value;
    final when = Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Balanced(
        child: Text(
          reminder == null
              ? texts.reminderNone
              : texts.reminderNext(shortDate(context, reminder.day), time),
          style: styles.bodySoft,
        ),
      ),
    );
    if (reminder == null || calendar == null) return when;
    final note = noteFor(
      context,
      reminder,
      detail: detail,
      format: ref.watch(moneyFormatProvider),
      calendar: calendar,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        when,
        Container(
          margin: cardMargin,
          padding: const EdgeInsets.fromLTRB(13, 12, 17, 13),
          decoration: BoxDecoration(
            color: Palette.of(context).field,
            borderRadius: BorderRadius.circular(Radii.tile),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              const IconTile(AppIcon.bell, tint: MoneyTint.need),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(texts.appName, style: styles.rowDetail),
                    Text(note.title, style: styles.rowTitle),
                    MoneyText(note.text, style: styles.rowDetail),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// What can be done when they do not come.
class _Missing extends ConsumerStatefulWidget {
  const _Missing({required this.canTest});

  final bool canTest;

  @override
  ConsumerState<_Missing> createState() => _MissingState();
}

class _MissingState extends ConsumerState<_Missing> {
  var _isOpen = false;

  Future<void> _test() async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await ref
        .read(reminderSchedulerProvider)
        .test(
          title: texts.reminderTestTitle,
          text: texts.reminderTestBody,
          channel: texts.reminders,
        );
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texts.reminderTestSent)));
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return GroupedList(
      lineStart: GroupedList.settingLine,
      children: [
        Semantics(
          expanded: _isOpen,
          child: SettingRow(
            icon: AppIcon.info,
            title: texts.remindersMissing,
            trailing: LineIcon(
              _isOpen ? AppIcon.minus : AppIcon.plus,
              size: 20,
              color: Palette.of(context).quiet,
            ),
            onTap: () => setState(() => _isOpen = !_isOpen),
          ),
        ),
        if (_isOpen)
          Padding(
            padding: const EdgeInsets.fromLTRB(17, 13, 17, 11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  texts.remindersMissingBody,
                  style: TextStyles.of(context).bodySoft,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    PillButton(
                      texts.openPhoneSettings,
                      onPressed: () => ref
                          .read(reminderSchedulerProvider)
                          .openSettings(ofApp: true),
                    ),
                    if (widget.canTest)
                      PillButton(texts.reminderTest, onPressed: _test),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Why none can come, and the way to where that is changed.
class _Problem extends StatelessWidget {
  const _Problem({required this.text, required this.onPressed});

  final String text;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: SurfaceCard(
      radius: Radii.list,
      padding: const EdgeInsets.fromLTRB(17, 14, 17, 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Balanced(
            child: Text(
              text,
              style: TextStyles.of(context).body
                  .copyWith(color: Palette.of(context).over),
            ),
          ),
          PillButton(Texts.of(context).openPhoneSettings, onPressed: onPressed),
        ],
      ),
    ),
  );
}
