import 'package:material_ui/material_ui.dart';

import 'palette.dart';

/// Flat surfaces, thin dividers, no shadows.
ThemeData themeFor(Palette palette) {
  final scheme = ColorScheme(
    brightness: palette.brightness,
    primary: palette.accent,
    onPrimary: palette.background,
    // Not the savings colour, which only ever means savings.
    secondary: palette.accent,
    onSecondary: palette.background,
    error: palette.over,
    onError: palette.background,
    surface: palette.background,
    onSurface: palette.ink,
    onSurfaceVariant: palette.muted,
    outline: palette.muted,
    outlineVariant: palette.line,
    surfaceTint: Colors.transparent,
  );
  TextStyle text(double size, FontWeight weight, {Color? color}) => TextStyle(
    fontSize: size,
    fontWeight: weight,
    height: 1.35,
    color: color ?? palette.ink,
  );

  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: palette.background,
    extensions: [palette],
    textTheme: TextTheme(
      headlineSmall: text(24, FontWeight.w600),
      titleMedium: text(17, FontWeight.w600),
      bodyLarge: text(16, FontWeight.w400),
      bodyMedium: text(16, FontWeight.w400, color: palette.muted),
      labelLarge: text(16, FontWeight.w600),
      labelMedium: text(13, FontWeight.w500, color: palette.muted),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: palette.background,
      foregroundColor: palette.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: palette.accent,
      linearTrackColor: palette.line,
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: palette.accent,
      thumbColor: palette.accent,
      inactiveTrackColor: palette.muted,
    ),
    dividerTheme: DividerThemeData(color: palette.line, space: 1, thickness: 1),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: palette.background,
      indicatorColor: palette.line,
      elevation: 0,
      height: 68,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? palette.ink
              : palette.muted,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
    ),
  );
}
