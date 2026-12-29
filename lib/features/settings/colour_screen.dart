import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/look.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/colour_math.dart';
import '../../ui/colour_names.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/lamp_colours.dart';
import '../../ui/large_text.dart';
import '../../ui/palette.dart';
import '../../ui/palette_for.dart';
import '../../ui/pill_choice.dart';
import '../../ui/sheet.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';
import '../../ui/theme.dart';
import '../../ui/field_label.dart';

/// Mixes an own accent or background. There is no way to make one that cannot
/// be read: how light it is, is not a choice, and the page says so when a
/// colour comes out differently.
class ColourScreen extends ConsumerStatefulWidget {
  const ColourScreen({required this.isAccent, super.key});

  /// Otherwise the background.
  final bool isAccent;

  @override
  ConsumerState<ColourScreen> createState() => _ColourScreenState();
}

class _ColourScreenState extends ConsumerState<ColourScreen> {
  final _code = TextEditingController();
  late final Look _look = ref.read(lookProvider).value ?? const Look();
  late Tint _draft = widget.isAccent
      ? _look.accent ?? const Tint(205, 85)
      : _look.tint ?? const Tint(255, 50);
  bool? _isDark;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _slide(Tint draft) => setState(() {
    _draft = draft;
    // It would no longer be the code of what is shown.
    _code.clear();
  });

  Future<void> _save(Tint used) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(settingsStoreProvider);
    final isAccent = widget.isAccent;
    await store.changeLook(
      (now) => isAccent ? now.withAccent(used) : now.withTint(used),
    );
    showUndo(
      messenger,
      texts,
      texts.coloursChanged,
      () => store.changeLook(
        (now) =>
            isAccent ? now.withAccent(_look.accent) : now.withTint(_look.tint),
      ),
    );
    if (mounted) closeSheet(context);
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final isDark = _isDark ?? Palette.of(context).brightness == Brightness.dark;
    final used = widget.isAccent ? nearestFree(_draft) : _draft;
    final look = widget.isAccent
        ? _look.withAccent(used)
        : _look.withTint(used);
    final dark = _look.trueBlack ? PaletteBase.black : PaletteBase.night;
    final preview = paletteFor(look, isDark ? dark : PaletteBase.day);
    final name = tintName(texts, used, isDark: isDark);
    final code = colourFromCode(_code.text);
    final isBadCode =
        code == null && _code.text.replaceFirst('#', '').length >= 6;
    final message = widget.isAccent && used != _draft
        ? switch (clashOf(_draft)) {
            Meaning.over => texts.colourLikeOver,
            _ => texts.colourLikeAvailable,
          }
        : code != null
        ? (widget.isAccent ? texts.colourShownAs : texts.backgroundShownAs)(
            hexOf(_shown(look, PaletteBase.day)),
            hexOf(_shown(look, dark)),
          )
        : null;

    final sliders = SliderTheme.of(context).copyWith(
      thumbColor: Palette.of(context).ink,
      activeTrackColor: Palette.of(context).link,
      inactiveTrackColor: Palette.of(context).track,
      trackHeight: 14,
      activeTickMarkColor: Colors.transparent,
      inactiveTickMarkColor: Colors.transparent,
    );

    return HeroPage(
      title: widget.isAccent ? texts.accent : texts.backgrounds,
      space: 20,
      hero: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            _Preview(palette: preview),
            PillChoice(
              choices: [(false, texts.themeLight), (true, texts.themeDark)],
              chosen: isDark,
              onChanged: (isDark) => setState(() => _isDark = isDark),
            ),
          ],
        ),
      ),
      liftsFooter: true,
      footer: MainButton(texts.save, height: 56, onPressed: () => _save(used)),
      slivers: [
        SliverList.list(
          children: [
            const SizedBox(height: 16),
            SurfaceCard(
              padding: const EdgeInsets.fromLTRB(17, 15, 17, 17),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(texts.colourHue(name), style: styles.settingTitle),
                  SliderTheme(
                    data: sliders.copyWith(trackShape: const _HueTrack()),
                    child: Slider(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 2,
                        vertical: 14,
                      ),
                      max: 355,
                      divisions: 71,
                      value: (_draft.hue / 5).floor() * 5,
                      semanticFormatterCallback: (_) => name,
                      onChanged: (hue) =>
                          _slide(Tint(hue.round(), _draft.strength)),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    texts.colourStrength(_draft.strength),
                    style: styles.settingTitle,
                  ),
                  SliderTheme(
                    data: sliders,
                    child: Slider(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 2,
                        vertical: 14,
                      ),
                      max: 100,
                      divisions: 20,
                      value: _draft.strength.toDouble(),
                      semanticFormatterCallback: (value) =>
                          texts.colourStrength(value.round()),
                      onChanged: (strength) =>
                          _slide(Tint(_draft.hue, strength.round())),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _code,
                    // What becomes of the colour stands below the field.
                    scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 130),
                    autocorrect: false,
                    enableSuggestions: false,
                    textCapitalization: TextCapitalization.characters,
                    inputFormatters: [LengthLimitingTextInputFormatter(7)],
                    decoration: InputDecoration(
                      label: FieldLabel(texts.colourCode),
                      helperText: texts.colourCodeHint,
                      helperMaxLines: 3,
                      errorText: isBadCode ? texts.colourCodeWrong : null,
                      errorMaxLines: 3,
                    ),
                    onChanged: (text) => setState(() {
                      if (colourFromCode(text) case final color?) {
                        _draft = widget.isAccent
                            ? tintOf(color)
                            : backgroundTintOf(color);
                      }
                    }),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
              child: Semantics(
                liveRegion: true,
                child: Text(message ?? '', style: styles.bodySoft),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Color _shown(Look look, PaletteBase base) {
    final palette = paletteFor(look, base);
    return widget.isAccent
        ? palette.accent
        // True black never changes. Its sheets do.
        : base == PaletteBase.black
        ? palette.surface
        : palette.background;
  }
}

/// The colours in use, on a small page of their own.
class _Preview extends StatelessWidget {
  const _Preview({required this.palette});

  final Palette palette;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final edge = Palette.of(context).line;
    return Semantics(
      label: texts.colourPreview,
      child: ExcludeSemantics(
        child: ExcludeFocus(
          child: IgnorePointer(
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: Theme(
                data: themeFor(palette, script: TextStyles.of(context).script),
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(Radii.card),
                    border: Border.all(color: edge),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(Radii.card),
                    child: ColoredBox(
                      color: palette.background,
                      child: Builder(builder: _content),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    // Three beside each other would leave the button no room for its word.
    var words = 0.0;
    for (final (text, style) in [
      (texts.save, styles.smallButton),
      (texts.today, styles.smallButton),
      (texts.change, styles.linkText),
    ]) {
      words += widthOfText(context, text, style);
    }
    final isNarrow =
        hasLargeText(context) || MediaQuery.widthOf(context) < words + 190;
    final button = MainButton(texts.save, height: 40, onPressed: () {});
    final others = [
      DecoratedBox(
        decoration: ShapeDecoration(
          color: palette.chosen,
          shape: Radii.buttonShape,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Text(
            texts.today,
            style: styles.smallButton.copyWith(color: palette.onChosen),
          ),
        ),
      ),
      Text(texts.change, style: styles.linkText),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ColoredBox(
          color: palette.hero.background,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 34),
            child: Row(
              spacing: 4,
              children: [
                Expanded(flex: 3, child: _part(palette.hero.fixed)),
                Expanded(flex: 2, child: _part(LampColours.left)),
              ],
            ),
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -18),
          child: SurfaceCard(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            radius: Radii.tile,
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Row(
                  spacing: 10,
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: palette.check,
                        shape: BoxShape.circle,
                      ),
                      child: LineIcon(
                        AppIcon.check,
                        size: 16,
                        color: palette.onCheck,
                      ),
                    ),
                    Expanded(
                      child: Text(texts.colourExample, style: styles.rowDetail),
                    ),
                  ],
                ),
                if (isNarrow) ...[
                  button,
                  Wrap(
                    spacing: 10,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: others,
                  ),
                ] else
                  Row(
                    spacing: 10,
                    children: [
                      Expanded(child: button),
                      ...others,
                    ],
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static Widget _part(Color color) => Container(
    height: 12,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(3),
    ),
  );
}

/// All hues in a row, in flat steps.
class _HueTrack extends RoundedRectSliderTrackShape {
  const _HueTrack();

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isDiscrete = false,
    bool isEnabled = false,
    double additionalActiveTrackHeight = 2,
  }) {
    final rect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    context.canvas
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(rect, const Radius.circular(7)));
    const steps = 36;
    for (var i = 0; i < steps; i++) {
      final hue = (textDirection == TextDirection.ltr ? i : steps - 1 - i) * 10;
      context.canvas.drawRect(
        Rect.fromLTWH(
          rect.left + rect.width * i / steps,
          rect.top,
          rect.width / steps + 0.5,
          rect.height,
        ),
        Paint()..color = fromOklch(0.65, 0.12, hue.toDouble()),
      );
    }
    context.canvas.restore();
  }
}
