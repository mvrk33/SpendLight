import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../state/lock.dart';
import '../../state/providers.dart';
import '../../state/reminders.dart';
import '../../data/stores/settings_store.dart';
import '../../domain/calendar.dart';
import '../../l10n/app_localizations.dart';

String startDayName(Texts texts, StartDay day) =>
    day.isLast ? texts.monthStartLast : texts.monthStartDay(day.day);

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  /// Asks for the PIN first when there is one.
  Future<void> _afterConfirming(
    BuildContext context,
    WidgetRef ref,
    String path,
  ) async {
    if (ref.read(lockProvider).value?.hasLock ?? false) {
      final isOwner = await context.push<bool>('/confirm') ?? false;
      if (!isOwner) return;
    }
    if (context.mounted) await context.push(path);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final chosen = ref.watch(themeChoiceProvider).value ?? ThemeChoice.system;
    return Scaffold(
      appBar: AppBar(title: Text(texts.settings)),
      body: ListView(
        children: [
          ListTile(
            onTap: () => context.push('/settings/month-start'),
            title: Text(texts.monthStart, style: styles.bodyLarge),
            subtitle: Text(
              startDayName(
                texts,
                ref.watch(calendarProvider).value?.current ?? const StartDay(1),
              ),
              style: styles.labelMedium,
            ),
            trailing: const Icon(Icons.chevron_right),
          ),
          ListTile(
            onTap: () => context.push('/categories'),
            title: Text(texts.categories, style: styles.bodyLarge),
            trailing: const Icon(Icons.chevron_right),
          ),
          ListTile(
            onTap: () => context.push('/settings/reminders'),
            title: Text(texts.reminders, style: styles.bodyLarge),
            subtitle: Text(
              !(ref.watch(reminderSettingsProvider).value?.isOn ?? false)
                  ? texts.lockOff
                  : ref.watch(reminderStatusProvider).value?.allowed ?? true
                  ? texts.lockOn
                  : texts.remindersOnBlocked,
              style: styles.labelMedium,
            ),
            trailing: const Icon(Icons.chevron_right),
          ),
          ListTile(
            onTap: () => _afterConfirming(context, ref, '/files'),
            title: Text(texts.files, style: styles.bodyLarge),
            subtitle: Text(texts.filesHint, style: styles.labelMedium),
            trailing: const Icon(Icons.chevron_right),
          ),
          const Divider(),
          ListTile(
            onTap: () => _afterConfirming(context, ref, '/settings/lock'),
            title: Text(texts.appLock, style: styles.bodyLarge),
            subtitle: Text(
              (ref.watch(lockProvider).value?.hasLock ?? false)
                  ? texts.lockOn
                  : texts.lockOff,
              style: styles.labelMedium,
            ),
            trailing: const Icon(Icons.chevron_right),
          ),
          SwitchListTile(
            value: ref.watch(hideAmountsProvider).value ?? false,
            onChanged: ref.read(settingsStoreProvider).setHideAmounts,
            title: Text(texts.hideAmounts, style: styles.bodyLarge),
            subtitle: Text(texts.hideAmountsHint, style: styles.labelMedium),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Semantics(
              header: true,
              child: Text(texts.theme, style: styles.titleMedium),
            ),
          ),
          RadioGroup<ThemeChoice>(
            groupValue: chosen,
            onChanged: (choice) {
              if (choice != null) {
                ref.read(settingsStoreProvider).setTheme(choice);
              }
            },
            child: Column(
              children: [
                for (final choice in ThemeChoice.values)
                  RadioListTile(
                    value: choice,
                    title: Text(switch (choice) {
                      ThemeChoice.system => texts.themeSystem,
                      ThemeChoice.light => texts.themeLight,
                      ThemeChoice.dark => texts.themeDark,
                      ThemeChoice.black => texts.themeBlack,
                    }, style: styles.bodyLarge),
                  ),
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(texts.privacyNote, style: styles.bodyMedium),
          ),
          ListTile(
            onTap: () => _afterConfirming(context, ref, '/erase'),
            title: Text(
              texts.erase,
              style: styles.bodyLarge!.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
            subtitle: Text(texts.eraseHint, style: styles.labelMedium),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
