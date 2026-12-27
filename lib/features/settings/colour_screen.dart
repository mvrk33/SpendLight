import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/look.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../ui/colour_math.dart';
import '../../ui/colour_names.dart';
import '../../ui/lamp_colours.dart';
import '../../ui/palette.dart';
import '../../ui/palette_for.dart';
import '../../ui/sheet.dart';
import '../../ui/theme.dart';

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
    final styles = Theme.of(context).textTheme;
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
      activeTrackColor: Palette.of(context).muted,
      inactiveTrackColor: Palette.of(context).muted,
      trackHeight: 12,
      activeTickMarkColor: Colors.transparent,
      inactiveTickMarkColor: Colors.transparent,
    );

    final sample = Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: _Preview(palette: preview),
    );
    // Beside the keyboard the preview has to scroll away.
    final isLow =
        MediaQuery.sizeOf(context).height -
            MediaQuery.viewInsetsOf(context).bottom <
        480;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isAccent ? texts.accent : texts.backgrounds),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!isLow) sample,
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                // Always something, so that the fields below keep their place.
                // Otherwise the keyboard would close as it opens.
                if (isLow) sample else const SizedBox.shrink(),
                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: false, label: Text(texts.themeLight)),
                    ButtonSegment(value: true, label: Text(texts.themeDark)),
                  ],
                  selected: {isDark},
                  onSelectionChanged: (chosen) =>
                      setState(() => _isDark = chosen.single),
                ),
                const SizedBox(height: 16),
                Text(texts.colourHue(name), style: styles.bodyLarge),
                SliderTheme(
                  data: sliders.copyWith(trackShape: const _HueTrack()),
                  child: Slider(
                    max: 355,
                    divisions: 71,
                    value: (_draft.hue / 5).floor() * 5,
                    semanticFormatterCallback: (_) => name,
                    onChanged: (hue) =>
                        _slide(Tint(hue.round(), _draft.strength)),
                  ),
                ),
                Text(
                  texts.colourStrength(_draft.strength),
                  style: styles.bodyLarge,
                ),
                SliderTheme(
                  data: sliders,
                  child: Slider(
                    max: 100,
                    divisions: 20,
                    value: _draft.strength.toDouble(),
                    semanticFormatterCallback: (value) =>
                        texts.colourStrength(value.round()),
                    onChanged: (strength) =>
                        _slide(Tint(_draft.hue, strength.round())),
                  ),
                ),
                TextField(
                  controller: _code,
                  autocorrect: false,
                  enableSuggestions: false,
                  textCapitalization: TextCapitalization.characters,
                  inputFormatters: [LengthLimitingTextInputFormatter(7)],
                  decoration: InputDecoration(
                    labelText: texts.colourCode,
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
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child: Text(message ?? '', style: styles.bodyMedium),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: FilledButton(
              onPressed: () => _save(used),
              child: Text(texts.save),
            ),
          ),
        ],
      ),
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

/// The colours in use, on their own background.
class _Preview extends StatelessWidget {
  const _Preview({required this.palette});

  final Palette palette;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return Semantics(
      label: texts.colourPreview,
      child: ExcludeSemantics(
        child: IgnorePointer(
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: Theme(
              data: themeFor(palette),
              child: Builder(
                builder: (context) => Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: palette.background,
                    border: Border.all(color: palette.muted),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 10,
                    children: [
                      FractionallySizedBox(
                        widthFactor: 0.6,
                        alignment: AlignmentDirectional.centerStart,
                        child: Container(
                          height: 10,
                          decoration: const ShapeDecoration(
                            gradient: LinearGradient(
                              colors: LampColours.goldBeam,
                            ),
                            shape: StadiumBorder(),
                          ),
                        ),
                      ),
                      Text(
                        texts.colourExample,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      Wrap(
                        spacing: 12,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          FilledButton(
                            onPressed: () {},
                            child: Text(texts.save),
                          ),
                          ChoiceChip(
                            label: Text(texts.today),
                            selected: true,
                            showCheckmark: false,
                            onSelected: (_) {},
                          ),
                          Container(
                            width: 56,
                            height: 32,
                            decoration: BoxDecoration(
                              color: palette.surface,
                              border: Border.all(color: palette.line),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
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
      ..clipRRect(RRect.fromRectAndRadius(rect, const Radius.circular(6)));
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
