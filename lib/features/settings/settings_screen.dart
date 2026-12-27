import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../state/providers.dart';
import '../../data/stores/settings_store.dart';
import '../../l10n/app_localizations.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final chosen = ref.watch(themeChoiceProvider).value ?? ThemeChoice.system;
    return Scaffold(
      appBar: AppBar(title: Text(texts.settings)),
      body: ListView(
        children: [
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
        ],
      ),
    );
  }
}
