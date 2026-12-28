import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'palette.dart';
import 'scripts.dart';
import 'surfaces.dart';
import 'text_styles.dart';

/// Dresses every widget of Flutter in the look of the app, so that a page looks
/// right before anyone has worked on it. See [TextStyles.isTall].
ThemeData themeFor(Palette palette, {Script script = Script.latin}) {
  final styles = TextStyles(palette, script: script);
  final hero = palette.hero;
  const pill = Radii.buttonShape;
  // On a pressed button, a tenth of a shade of its own text.
  Color pressed(Color color) => color.withValues(alpha: 0.08);
  final edge = BorderSide(color: palette.quiet, width: 1.5);

  final scheme = ColorScheme(
    brightness: palette.brightness,
    primary: palette.accent,
    onPrimary: palette.onAccent,
    primaryContainer: palette.tonal,
    onPrimaryContainer: palette.ink,
    // Not the savings colour, which only ever means savings.
    secondary: palette.link,
    onSecondary: palette.background,
    secondaryContainer: palette.tonal,
    onSecondaryContainer: palette.ink,
    error: palette.over,
    onError: palette.background,
    surface: palette.background,
    onSurface: palette.ink,
    onSurfaceVariant: palette.muted,
    surfaceContainerLowest: palette.background,
    surfaceContainerLow: palette.surface,
    surfaceContainer: palette.surface,
    surfaceContainerHigh: palette.card,
    surfaceContainerHighest: palette.card,
    inverseSurface: hero.bar,
    onInverseSurface: hero.ink,
    inversePrimary: hero.link,
    outline: palette.quiet,
    outlineVariant: palette.line,
    surfaceTint: Colors.transparent,
  );

  final button = ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size(64, 52)),
    padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 24)),
    shape: const WidgetStatePropertyAll(pill),
    elevation: const WidgetStatePropertyAll(0),
    textStyle: WidgetStatePropertyAll(styles.mainButton),
  );
  final field = _FieldBorder(
    borderRadius: BorderRadius.circular(Radii.field),
    borderSide: BorderSide.none,
  );

  return ThemeData(
    colorScheme: scheme,
    fontFamily: fontName,
    fontFamilyFallback: script.fonts,
    scaffoldBackgroundColor: palette.background,
    canvasColor: palette.background,
    extensions: [
      palette,
      styles,
      _HeroTheme(palette, script: script),
    ],
    textTheme: styles.theme,
    iconTheme: IconThemeData(color: palette.ink),
    splashColor: pressed(palette.ink),
    highlightColor: pressed(palette.ink),
    disabledColor: palette.quiet,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: palette.link,
      selectionHandleColor: palette.link,
      selectionColor: palette.link.withValues(alpha: 0.3),
    ),
    appBarTheme: AppBarThemeData(
      backgroundColor: palette.background,
      foregroundColor: palette.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: styles.pageTitle,
      systemOverlayStyle: barIconsFor(palette),
    ),
    cardTheme: CardThemeData(
      color: palette.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: palette.cardShape(),
      clipBehavior: Clip.antiAlias,
    ),
    dividerTheme: DividerThemeData(color: palette.line, space: 1, thickness: 1),
    listTileTheme: ListTileThemeData(
      iconColor: palette.link,
      textColor: palette.ink,
      titleTextStyle: styles.settingTitle,
      subtitleTextStyle: styles.rowDetail,
      leadingAndTrailingTextStyle: styles.bodySoft,
    ),

    // Buttons.
    filledButtonTheme: FilledButtonThemeData(
      style: _coloured(button, palette, palette.accent, palette.onAccent),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: button.copyWith(
        foregroundColor: _unlessOff(palette, palette.ink),
        overlayColor: WidgetStatePropertyAll(pressed(palette.ink)),
        side: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? edge.copyWith(color: palette.line)
              : edge,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(64, 48)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 12),
        ),
        shape: const WidgetStatePropertyAll(pill),
        textStyle: WidgetStatePropertyAll(styles.smallButton),
        foregroundColor: _unlessOff(palette, palette.link),
        overlayColor: WidgetStatePropertyAll(pressed(palette.ink)),
      ),
    ),

    // Chips and switches.
    chipTheme: ChipThemeData(
      color: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? palette.chosen
            : states.contains(WidgetState.disabled)
            ? palette.field
            : palette.card,
      ),
      labelStyle: styles.smallButton.copyWith(
        color: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? palette.onChosen
              : states.contains(WidgetState.disabled)
              ? palette.quiet
              : palette.ink,
        ),
      ),
      side: WidgetStateBorderSide.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ||
                states.contains(WidgetState.disabled)
            ? const BorderSide(color: Colors.transparent, width: 1.5)
            : BorderSide(color: palette.link, width: 1.5),
      ),
      shape: pill,
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
      iconTheme: IconThemeData(color: palette.link, size: 20),
      checkmarkColor: palette.onChosen,
      elevation: 0,
      pressElevation: 0,
    ),
    switchTheme: SwitchThemeData(
      trackColor: _onOff(palette.check, Colors.transparent),
      trackOutlineColor: _onOff(Colors.transparent, palette.quiet),
      trackOutlineWidth: const WidgetStatePropertyAll(2),
      thumbColor: _onOff(palette.onCheck, palette.quiet),
      overlayColor: WidgetStatePropertyAll(pressed(palette.ink)),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: const CircleBorder(),
      side: BorderSide(color: palette.quiet, width: 2),
      fillColor: _onOff(palette.check, Colors.transparent),
      checkColor: WidgetStatePropertyAll(palette.onCheck),
    ),
    radioTheme: RadioThemeData(fillColor: _onOff(palette.link, palette.quiet)),
    sliderTheme: SliderThemeData(
      activeTrackColor: palette.link,
      thumbColor: palette.link,
      inactiveTrackColor: palette.quiet,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: palette.link,
      linearTrackColor: palette.track,
    ),

    // Fields. The label says what belongs there, also while it is filled.
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: palette.field,
      border: field,
      enabledBorder: field,
      disabledBorder: field,
      focusedBorder: field.copyWith(
        borderSide: BorderSide(color: palette.link, width: 2),
      ),
      errorBorder: field.copyWith(
        borderSide: BorderSide(color: palette.over, width: 1.5),
      ),
      focusedErrorBorder: field.copyWith(
        borderSide: BorderSide(color: palette.over, width: 2),
      ),
      labelStyle: styles.label,
      floatingLabelStyle: styles.label,
      hintStyle: styles.label,
      prefixStyle: styles.label,
      suffixStyle: styles.label,
      helperStyle: styles.rowDetail,
      errorStyle: styles.rowDetail.copyWith(color: palette.over),
      iconColor: palette.muted,
      prefixIconColor: palette.muted,
      suffixIconColor: palette.muted,
    ),

    // What lies above a page.
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: palette.surface,
      elevation: 0,
      modalElevation: 0,
      shape: palette.sheetShape,
      clipBehavior: Clip.antiAlias,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: palette.surface,
      elevation: 0,
      shape: palette.cardShape(),
      titleTextStyle: styles.sheetTitle,
      contentTextStyle: styles.label,
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      barrierColor: const Color(0xB3060A16),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: palette.bar,
      elevation: 6,
      shadowColor: const Color(0x66000000),
      shape: palette.cardShape(radius: Radii.tile),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? styles.body.copyWith(color: palette.quiet)
            : styles.body,
      ),
    ),
    // The same ink in both themes, so that it never looks like a card.
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: hero.bar,
      contentTextStyle: styles.body.copyWith(color: hero.ink),
      actionTextColor: hero.link,
      closeIconColor: hero.muted,
      elevation: 0,
      insetPadding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      shape: hero.cardShape(radius: Radii.tile),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: ShapeDecoration(color: hero.bar, shape: pill),
      textStyle: styles.rowDetail.copyWith(color: hero.ink),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: palette.surface,
      elevation: 0,
      shape: palette.cardShape(),
      headerForegroundColor: palette.ink,
      headerHelpStyle: styles.rowDetail,
      // Smaller than other titles, so that large text does not cut off the date.
      headerHeadlineStyle: styles.section,
      weekdayStyle: styles.rowDetail,
      dayStyle: styles.body,
      dayForegroundColor: _day(palette, palette.ink),
      dayBackgroundColor: _onOff(palette.accent, Colors.transparent),
      todayForegroundColor: _day(palette, palette.link),
      todayBackgroundColor: _onOff(palette.accent, Colors.transparent),
      todayBorder: BorderSide(color: palette.link, width: 1.5),
      yearForegroundColor: _day(palette, palette.ink),
      yearBackgroundColor: _onOff(palette.accent, Colors.transparent),
      dividerColor: palette.line,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: palette.background,
      indicatorColor: palette.tonal,
      elevation: 0,
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? styles.tabChosen
            : styles.tab,
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? palette.ink
              : palette.muted,
        ),
      ),
    ),
  );
}

/// The outline of a filled field, with the label inside it instead of on it.
class _FieldBorder extends OutlineInputBorder {
  const _FieldBorder({super.borderSide, super.borderRadius});

  @override
  bool get isOutline => false;

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0,
    double gapPercentage = 0,
    TextDirection? textDirection,
  }) =>
      // Without the gap for a label that would stand on the line.
      super.paint(canvas, rect, textDirection: textDirection);

  @override
  _FieldBorder copyWith({
    BorderSide? borderSide,
    BorderRadius? borderRadius,
    double? gapPadding,
  }) => _FieldBorder(
    borderSide: borderSide ?? this.borderSide,
    borderRadius: borderRadius ?? this.borderRadius,
  );
}

/// The clock and battery of the phone above a page in these colours.
SystemUiOverlayStyle barIconsFor(Palette palette) =>
    (palette.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
        .copyWith(statusBarColor: Colors.transparent);

/// Beside the words of a [tonalButton].
const tonalButtonSide = 16.0;

/// A small button for a [FilledButton], such as "Mark paid". 40 high, and still
/// 48 to the touch.
ButtonStyle tonalButton(BuildContext context) {
  final palette = Palette.of(context);
  return _coloured(
    const ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(48, 38)),
      // The space above and below only shows with large text.
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: tonalButtonSide, vertical: 6),
      ),
      tapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
    ),
    palette,
    palette.tonal,
    palette.link,
  ).copyWith(
    textStyle: WidgetStatePropertyAll(TextStyles.of(context).smallButton),
  );
}

/// A button on the page that is not the main thing, for a [FilledButton].
ButtonStyle quietButton(BuildContext context) {
  final palette = Palette.of(context);
  return _coloured(const ButtonStyle(), palette, palette.tonal, palette.link);
}

/// The large button that puts money away for goals, for a [FilledButton].
ButtonStyle setAsideButton(BuildContext context) {
  final palette = Palette.of(context);
  return _coloured(
    const ButtonStyle(),
    palette,
    palette.setAside,
    palette.onSetAside,
  );
}

ButtonStyle _coloured(
  ButtonStyle shape,
  Palette palette,
  Color fill,
  Color text,
) => shape.copyWith(
  backgroundColor: WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.disabled) ? palette.field : fill,
  ),
  foregroundColor: _unlessOff(palette, text),
  overlayColor: WidgetStatePropertyAll(text.withValues(alpha: 0.08)),
);

WidgetStateProperty<Color> _unlessOff(Palette palette, Color color) =>
    WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.disabled) ? palette.quiet : color,
    );

WidgetStateProperty<Color> _onOff(Color on, Color off) =>
    WidgetStateProperty.resolveWith(
      (states) => !states.contains(WidgetState.selected)
          ? off
          : states.contains(WidgetState.disabled)
          ? on.withValues(alpha: 0.5)
          : on,
    );

WidgetStateProperty<Color> _day(Palette palette, Color color) =>
    WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? palette.onAccent
          : states.contains(WidgetState.disabled)
          // Faint on purpose: these days cannot be chosen.
          ? palette.quiet.withValues(alpha: 0.6)
          : color,
    );

/// The theme inside a hero, made once and only when a hero is shown.
class _HeroTheme extends ThemeExtension<_HeroTheme> {
  _HeroTheme(this.page, {required this.script});

  final Palette page;
  final Script script;
  late final ThemeData data = themeFor(page.hero, script: script);
  late final ThemeData coloured = themeFor(page.coloured, script: script);

  @override
  _HeroTheme copyWith() => this;

  @override
  _HeroTheme lerp(_HeroTheme? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

/// Everything inside wears the colours of the header. For the content of a hero,
/// which is blue on every page.
class HeroColours extends StatelessWidget {
  const HeroColours({required this.child, this.isColoured = false, super.key});

  final Widget child;

  /// Whether it lies on a card with a colour of its own, which it also has in
  /// true black.
  final bool isColoured;

  @override
  Widget build(BuildContext context) {
    final themes = Theme.of(context).extension<_HeroTheme>()!;
    final theme = isColoured ? themes.coloured : themes.data;
    return Theme(
      data: theme,
      child: DefaultTextStyle(style: theme.textTheme.bodyLarge!, child: child),
    );
  }
}
