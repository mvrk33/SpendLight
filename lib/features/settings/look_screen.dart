import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/look.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/colour_names.dart';
import '../../ui/colour_swatch.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/list_row.dart';
import '../../ui/palette.dart';
import '../../ui/palette_for.dart';
import '../../ui/section_header.dart';
import '../../ui/sheet.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';
import 'choice.dart';
import 'small_phone.dart';

/// Theme and colours. Everything applies at once, and the phones at the top
/// show it for the theme that is not in use as well.
class LookScreen extends ConsumerWidget {
  const LookScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final look = ref.watch(lookProvider).value ?? const Look();
    final store = ref.read(settingsStoreProvider);
    final base = !Palette.of(context).isDark
        ? PaletteBase.day
        : look.trueBlack
        ? PaletteBase.black
        : PaletteBase.night;
    final isOwnAccent = !readyAccents.containsValue(look.accent);
    final isOwnTint = !readyTints.containsValue(look.tint);

    Widget accent(String name, Tint? tint, bool isChosen, VoidCallback onTap) {
      final palette = paletteFor(look.withAccent(tint), base);
      return SwatchTile.dot(
        name: name,
        color: palette.accent,
        check: palette.onAccent,
        isChosen: isChosen,
        onTap: onTap,
      );
    }

    void openAccent() => context.push('/settings/look/accent');
    void openBackground() => context.push('/settings/look/background');

    return HeroPage(
      title: texts.look,
      space: 22,
      hero: _Modes(look),
      slivers: [
        SliverList.list(
          children: [
            const SizedBox(height: 6),
            Section(
              header: SectionHeader(title: texts.accent),
              child: SurfaceCard(
                padding: const EdgeInsets.fromLTRB(9, 9, 9, 9),
                child: SwatchGrid(
                  children: [
                    for (final MapEntry(:key, :value) in readyAccents.entries)
                      accent(
                        readyColourName(texts, key),
                        value,
                        look.accent == value,
                        () => store.changeLook((now) => now.withAccent(value)),
                      ),
                    if (isOwnAccent)
                      accent(texts.colourOwn, look.accent, true, openAccent)
                    else
                      SwatchTile.none(name: texts.colourOwn, onTap: openAccent),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Section(
              header: SectionHeader(title: texts.backgrounds),
              child: SurfaceCard(
                padding: const EdgeInsets.fromLTRB(9, 9, 9, 9),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (look.trueBlack)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
                        child: Text(
                          texts.backgroundsBlack,
                          style: styles.rowDetail,
                        ),
                      ),
                    SwatchGrid(
                      children: [
                        for (final MapEntry(:key, :value) in readyTints.entries)
                          SwatchTile.page(
                            name: readyColourName(texts, key),
                            palette: paletteFor(look.withTint(value), base),
                            isChosen: look.tint == value,
                            onTap: () =>
                                store.changeLook((now) => now.withTint(value)),
                          ),
                        if (isOwnTint)
                          SwatchTile.page(
                            name: texts.colourOwn,
                            palette: paletteFor(look, base),
                            isChosen: true,
                            onTap: openBackground,
                          )
                        else
                          SwatchTile.none(
                            name: texts.colourOwn,
                            isPage: true,
                            onTap: openBackground,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (look.hasOwnColours)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: LinkButton(
                    texts.coloursOriginal,
                    icon: AppIcon.undo,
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
                  ),
                ),
              ),
            const SizedBox(height: 14),
            GroupedList(
              lineStart: GroupedList.settingLine,
              children: [
                SwitchRow(
                  icon: AppIcon.contrast,
                  title: texts.themeBlack,
                  details: texts.themeBlackHint,
                  isOn: look.trueBlack,
                  onChanged: (on) =>
                      store.changeLook((now) => now.change(trueBlack: on)),
                ),
                SwitchRow(
                  icon: AppIcon.eye,
                  title: texts.strongText,
                  details: texts.strongTextHint,
                  isOn: look.strongText,
                  onChanged: (on) =>
                      store.changeLook((now) => now.change(strongText: on)),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

/// The themes as three phones in the colours that are chosen now.
class _Modes extends ConsumerWidget {
  const _Modes(this.look);

  final Look look;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final day = paletteFor(look, PaletteBase.day);
    final night = paletteFor(
      look,
      look.trueBlack ? PaletteBase.black : PaletteBase.night,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
      child: LayoutBuilder(
        builder: (context, size) {
          final modes = [
            (LookMode.system, texts.themeSystem, day, night),
            (LookMode.light, texts.themeLight, day, null),
            (LookMode.dark, texts.themeDark, night, null),
          ];
          final beside = math.min(size.maxWidth / 3 - 18, 112.0);
          final areBeside = modes.every(
            (mode) => namesFit(
              context,
              mode.$2,
              TextStyles.of(context).smallButton,
              width: beside + _Mode.around,
              lines: 3,
            ),
          );
          final width = areBeside ? beside : 72.0;
          return Flex(
            direction: areBeside ? Axis.horizontal : Axis.vertical,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: areBeside
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.stretch,
            children: [
              for (final (mode, name, palette, other) in modes)
                _Mode(
                  isRow: !areBeside,
                  name: name,
                  isChosen: look.mode == mode,
                  onTap: () => ref
                      .read(settingsStoreProvider)
                      .changeLook((now) => now.change(mode: mode)),
                  phone: SmallPhone(
                    palette: palette,
                    other: other,
                    width: width,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Mode extends StatelessWidget {
  const _Mode({
    required this.name,
    required this.isChosen,
    required this.onTap,
    required this.phone,
    required this.isRow,
  });

  final String name;
  final bool isChosen;
  final VoidCallback onTap;
  final SmallPhone phone;

  /// Whether the name stands beside the phone, and not below it.
  final bool isRow;

  /// Of the frame, beside the phone.
  static const around = 10.0;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final styles = TextStyles.of(context);
    // The corners of the picture follow its size.
    final corner = SmallPhone.cornerFor(phone.width);
    final frame = Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(corner + 5),
        border: Border.all(
          width: 2,
          color: isChosen ? palette.link : palette.line,
        ),
      ),
      child: phone,
    );
    final words = WholeWords(
      name,
      styles.smallButton,
      child: Text(
        name,
        textAlign: isRow ? TextAlign.start : TextAlign.center,
        style: isChosen
            ? styles.smallButton
            : styles.smallButton.copyWith(
                color: palette.muted,
                fontWeight: FontWeight.w500,
              ),
      ),
    );
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: isChosen,
      label: name,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Radii.tile),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
          child: isRow
              ? Row(
                  spacing: 12,
                  children: [
                    frame,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 4,
                        children: [
                          ChoiceDot(isChosen: isChosen),
                          words,
                        ],
                      ),
                    ),
                  ],
                )
              : SizedBox(
                  width: phone.width + around,
                  child: Column(
                    children: [
                      frame,
                      const SizedBox(height: 10),
                      ChoiceDot(isChosen: isChosen),
                      const SizedBox(height: 4),
                      words,
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
