import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/layout_prefs.dart';
import '../../l10n/app_localizations.dart';
import '../../state/layout.dart';
import '../../state/providers.dart';
import '../../ui/sheet.dart';
import 'tabs_screen.dart';

/// How the sheet for a new expense looks and saves.
class QuickEntryScreen extends ConsumerWidget {
  const QuickEntryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final prefs = ref.watch(quickEntryProvider).value ?? const QuickEntry();
    final store = ref.read(settingsStoreProvider);
    final most = mostColumns(
      // As wide as the sheet, less its edges.
      width: MediaQuery.sizeOf(context).width - 32,
      scale: MediaQuery.textScalerOf(context).scale(13) / 13,
    );
    Widget title(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Semantics(
        header: true,
        child: Text(text, style: styles.titleMedium),
      ),
    );
    Widget toggle(
      String name,
      bool value,
      QuickEntry Function(QuickEntry now, bool on) change, {
      String? hint,
    }) => SwitchListTile(
      value: value,
      onChanged: (on) => store.changeQuickEntry((now) => change(now, on)),
      title: Text(name, style: styles.bodyLarge),
      subtitle: hint == null ? null : Text(hint, style: styles.labelMedium),
    );

    return Scaffold(
      appBar: AppBar(title: Text(texts.quickEntry)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          title(texts.quickEntrySaving),
          RadioGroup<bool>(
            groupValue: prefs.hasSaveButton,
            onChanged: (has) =>
                store.changeQuickEntry((now) => now.change(hasSaveButton: has)),
            child: Column(
              children: [
                RadioListTile(
                  value: false,
                  title: Text(texts.quickEntryTap, style: styles.bodyLarge),
                ),
                RadioListTile(
                  value: true,
                  title: Text(texts.quickEntryButton, style: styles.bodyLarge),
                ),
              ],
            ),
          ),
          title(texts.categories),
          if (most < 3)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(texts.quickEntryTwoFit, style: styles.bodyMedium),
            )
          else ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(texts.quickEntryColumns, style: styles.bodyMedium),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final count in QuickEntry.columnChoices)
                    if (count <= most)
                      ChoiceChip(
                        label: Text('$count'),
                        selected: count == (prefs.columns.clamp(2, most)),
                        showCheckmark: false,
                        onSelected: (_) => store.changeQuickEntry(
                          (now) => now.change(columns: count),
                        ),
                      ),
                ],
              ),
            ),
          ],
          ListTile(
            onTap: () => context.push('/categories'),
            title: Text(texts.quickEntryOrder, style: styles.bodyLarge),
            trailing: const Icon(Icons.chevron_right),
          ),
          title(texts.quickEntryFields),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            child: Text(texts.quickEntryFieldsHint, style: styles.bodyMedium),
          ),
          toggle(
            texts.date,
            prefs.hasDate,
            (now, on) => now.change(hasDate: on),
          ),
          toggle(
            texts.note,
            prefs.hasNote,
            (now, on) => now.change(hasNote: on),
          ),
          toggle(
            texts.payFromGoal,
            prefs.hasGoal,
            (now, on) => now.change(hasGoal: on),
          ),
          title(texts.quickEntryHand),
          toggle(
            texts.leftHanded,
            prefs.isLeftHanded,
            (now, on) => now.change(isLeftHanded: on),
            hint: texts.leftHandedHint,
          ),
          const SizedBox(height: 8),
          UsualLayoutButton(
            onPressed: prefs == const QuickEntry()
                ? null
                : () {
                    final before = prefs;
                    store.changeQuickEntry((_) => const QuickEntry());
                    showUndo(
                      ScaffoldMessenger.of(context),
                      texts,
                      texts.layoutReset,
                      () => store.changeQuickEntry((_) => before),
                    );
                  },
          ),
        ],
      ),
    );
  }
}
