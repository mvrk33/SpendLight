import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/backup/cloud/cloud_backup.dart';
import '../../domain/about.dart';
import '../../domain/calendar.dart';
import '../../domain/layout_prefs.dart';
import '../../domain/look.dart';
import '../../l10n/app_localizations.dart';
import '../../state/cloud.dart';
import '../../state/layout.dart';
import '../../state/lock.dart';
import '../../state/providers.dart';
import '../../state/reminders.dart';
import '../../ui/colour_names.dart';
import '../../ui/dates.dart';
import '../../ui/icons.dart';
import '../../ui/palette_for.dart';
import '../../ui/tab_look.dart';

String startDayName(Texts texts, StartDay day) =>
    day.isLast ? texts.monthStartLast : texts.monthStartDay(day.day);

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final tabs = ref.watch(tabLayoutProvider).value ?? const TabLayout();
    final month = ref.watch(monthLayoutProvider).value ?? const MonthLayout();
    final entry = ref.watch(quickEntryProvider).value ?? const QuickEntry();
    final look = ref.watch(lookProvider).value ?? const Look();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Widget title(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Semantics(
        header: true,
        child: Text(text, style: styles.titleMedium),
      ),
    );
    Widget row(
      String name,
      VoidCallback onTap, {
      String? hint,
      AppIcon? icon,
    }) => ListTile(
      onTap: onTap,
      leading: icon == null ? null : LineIcon(icon),
      title: Text(name, style: styles.bodyLarge),
      subtitle: hint == null ? null : Text(hint, style: styles.labelMedium),
      trailing: const Icon(Icons.chevron_right),
    );

    return Scaffold(
      appBar: AppBar(title: Text(texts.settings)),
      body: ListView(
        children: [
          title(texts.settingsPages),
          for (final tab in tabs.others)
            row(
              tabName(texts, tab),
              () => context.push(tabPath(tab)),
              icon: tabIcon(tab),
            ),
          const Divider(),
          title(texts.settingsMonths),
          row(
            texts.monthStart,
            () => context.push('/settings/month-start'),
            hint: startDayName(
              texts,
              ref.watch(calendarProvider).value?.current ?? const StartDay(1),
            ),
          ),
          row(texts.categories, () => context.push('/categories')),
          row(
            texts.reminders,
            () => context.push('/settings/reminders'),
            hint: !(ref.watch(reminderSettingsProvider).value?.isOn ?? false)
                ? texts.lockOff
                : ref.watch(reminderStatusProvider).value?.allowed ?? true
                ? texts.lockOn
                : texts.remindersOnBlocked,
          ),
          const Divider(),
          title(texts.settingsLook),
          row(
            texts.look,
            () => context.push('/settings/look'),
            hint: [
              switch (look.mode) {
                LookMode.system => texts.themeSystem,
                LookMode.light => texts.themeLight,
                LookMode.dark => texts.themeDark,
              },
              if (look.accent != null)
                chosenColourName(
                  texts,
                  look.accent,
                  readyAccents,
                  isDark: isDark,
                ),
            ].join(', '),
          ),
          row(
            texts.tabs,
            () => context.push('/settings/tabs'),
            hint: [
              texts.tabMonth,
              for (final tab in tabs.tabs) tabName(texts, tab),
            ].join(', '),
          ),
          row(
            texts.monthLayout,
            () => context.push('/settings/month'),
            hint: month == const MonthLayout()
                ? texts.layoutIsUsual
                : texts.layoutIsOwn,
          ),
          row(
            texts.quickEntry,
            () => context.push('/settings/adding'),
            hint: entry.hasSaveButton
                ? texts.quickEntryButton
                : texts.quickEntryTap,
          ),
          const Divider(),
          title(texts.settingsPrivacy),
          row(
            texts.appLock,
            () => openAfterConfirming(context, ref, '/settings/lock'),
            hint: (ref.watch(lockProvider).value?.hasLock ?? false)
                ? texts.lockOn
                : texts.lockOff,
          ),
          SwitchListTile(
            value: ref.watch(hideAmountsProvider).value ?? false,
            onChanged: ref.read(settingsStoreProvider).setHideAmounts,
            title: Text(texts.hideAmounts, style: styles.bodyLarge),
            subtitle: Text(texts.hideAmountsHint, style: styles.labelMedium),
          ),
          row(
            texts.files,
            () => openAfterConfirming(context, ref, '/files'),
            hint: switch (ref.watch(cloudProvider).value) {
              CloudView(needsUser: true) => texts.cloudNeedsYou,
              CloudView(isOn: true, state: CloudState(:final lastAt?)) =>
                texts.cloudLast(momentName(context, lastAt)),
              _ => texts.filesHint,
            },
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(texts.privacyNote, style: styles.bodyMedium),
          ),
          ListTile(
            onTap: () => openAfterConfirming(context, ref, '/erase'),
            title: Text(
              texts.erase,
              style: styles.bodyLarge!.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
            subtitle: Text(texts.eraseHint, style: styles.labelMedium),
          ),
          const Divider(),
          row(
            texts.about,
            () => context.push('/settings/about'),
            hint: texts.aboutVersion(appVersion),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
