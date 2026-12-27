import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/look.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../ui/colour_names.dart';
import '../../ui/colour_swatch.dart';
import '../../ui/palette.dart';
import '../../ui/palette_for.dart';
import '../../ui/sheet.dart';

/// Theme and colours. Everything applies at once: the app is the preview.
class LookScreen extends ConsumerWidget {
  const LookScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final look = ref.watch(lookProvider).value ?? const Look();
    final store = ref.read(settingsStoreProvider);
    final isDark = Palette.of(context).brightness == Brightness.dark;
    final base = !isDark
        ? PaletteBase.day
        : look.trueBlack
        ? PaletteBase.black
        : PaletteBase.night;
    final isOwnAccent = !readyAccents.containsValue(look.accent);
    final isOwnTint = !readyTints.containsValue(look.tint);

    Widget title(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Semantics(
        header: true,
        child: Text(text, style: styles.titleMedium),
      ),
    );
    Widget accent(String name, Tint? tint, bool isChosen, VoidCallback onTap) {
      final palette = paletteFor(look.withAccent(tint), base);
      return SwatchTile.dot(
        name: name,
        color: palette.accent,
        check: palette.background,
        isChosen: isChosen,
        onTap: onTap,
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(texts.look)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          title(texts.theme),
          RadioGroup<LookMode>(
            groupValue: look.mode,
            onChanged: (mode) =>
                store.changeLook((now) => now.change(mode: mode)),
            child: Column(
              children: [
                for (final (mode, name) in [
                  (LookMode.system, texts.themeSystem),
                  (LookMode.light, texts.themeLight),
                  (LookMode.dark, texts.themeDark),
                ])
                  RadioListTile(
                    value: mode,
                    title: Text(name, style: styles.bodyLarge),
                  ),
              ],
            ),
          ),
          SwitchListTile(
            value: look.trueBlack,
            onChanged: (on) =>
                store.changeLook((now) => now.change(trueBlack: on)),
            title: Text(texts.themeBlack, style: styles.bodyLarge),
            subtitle: Text(texts.themeBlackHint, style: styles.labelMedium),
          ),
          SwitchListTile(
            value: look.strongText,
            onChanged: (on) =>
                store.changeLook((now) => now.change(strongText: on)),
            title: Text(texts.strongText, style: styles.bodyLarge),
            subtitle: Text(texts.strongTextHint, style: styles.labelMedium),
          ),
          const Divider(),
          title(texts.accent),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Wrap(
              children: [
                for (final MapEntry(:key, :value) in readyAccents.entries)
                  accent(
                    readyColourName(texts, key),
                    value,
                    look.accent == value,
                    () => store.changeLook((now) => now.withAccent(value)),
                  ),
                if (isOwnAccent)
                  accent(
                    texts.colourOwn,
                    look.accent,
                    true,
                    () => context.push('/settings/look/accent'),
                  )
                else
                  SwatchTile.none(
                    name: texts.colourOwn,
                    onTap: () => context.push('/settings/look/accent'),
                  ),
              ],
            ),
          ),
          const Divider(height: 24),
          title(texts.backgrounds),
          if (look.trueBlack)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
              child: Text(texts.backgroundsBlack, style: styles.bodyMedium),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Wrap(
              children: [
                for (final MapEntry(:key, :value) in readyTints.entries)
                  SwatchTile.page(
                    name: readyColourName(texts, key),
                    palette: paletteFor(look.withTint(value), base),
                    isChosen: look.tint == value,
                    onTap: () => store.changeLook((now) => now.withTint(value)),
                  ),
                if (isOwnTint)
                  SwatchTile.page(
                    name: texts.colourOwn,
                    palette: paletteFor(look, base),
                    isChosen: true,
                    onTap: () => context.push('/settings/look/background'),
                  )
                else
                  SwatchTile.none(
                    name: texts.colourOwn,
                    onTap: () => context.push('/settings/look/background'),
                  ),
              ],
            ),
          ),
          if (look.hasOwnColours)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                child: TextButton(
                  onPressed: () {
                    store.changeLook(
                      (now) => now.withAccent(null).withTint(null),
                    );
                    showUndo(
                      ScaffoldMessenger.of(context),
                      texts,
                      texts.coloursChanged,
                      () => store.changeLook(
                        (now) =>
                            now.withAccent(look.accent).withTint(look.tint),
                      ),
                    );
                  },
                  child: Text(texts.coloursOriginal),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
