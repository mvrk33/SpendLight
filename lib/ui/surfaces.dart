import 'package:material_ui/material_ui.dart';

import 'palette.dart';

/// How round things are.
abstract final class Radii {
  static const sheet = 30.0;
  static const card = 24.0;

  /// Lists, the suggestion, and the groups of the settings.
  static const list = 24.0;

  /// The three amounts of the month, and small tiles.
  static const tile = 20.0;

  /// Buttons, chips and keys.
  static const button = 14.0;
  static const key = 14.0;
  static const lockKey = 22.0;
  static const categoryTile = 19.0;
  static const field = 16.0;

  /// The coloured cards.
  static const money = 26.0;

  static const buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(button)),
  );
}

/// What pages, cards, sheets and the bar are made of.
extension Surfaces on Palette {
  /// The outline of a card. The fill is up to the widget.
  RoundedRectangleBorder cardShape({double radius = Radii.card}) =>
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: isDark ? BorderSide(color: edge) : BorderSide.none,
      );

  ShapeDecoration cardBox({double radius = Radii.card}) => ShapeDecoration(
    color: card,
    shape: cardShape(radius: radius),
    shadows: cardShadow,
  );

  /// Two layers, as in daylight: a sharp one close by and a soft one below.
  List<BoxShadow> get cardShadow => isDark
      ? const [
          BoxShadow(
            offset: Offset(0, 8),
            blurRadius: 20,
            color: Color(0x4D000000),
          ),
        ]
      : const [
          BoxShadow(
            offset: Offset(0, 1),
            blurRadius: 2,
            color: Color(0x0D141822),
          ),
          BoxShadow(
            offset: Offset(0, 8),
            blurRadius: 22,
            color: Color(0x14202A5C),
          ),
        ];

  /// The bar with the tabs, over the full width.
  BoxDecoration get barBox => BoxDecoration(
    color: bar,
    border: Border(top: BorderSide(color: isDark ? edge : line)),
  );

  /// The same for buttons that stand on the lower edge of the screen.
  BoxDecoration get footBox =>
      _barWith(const BorderRadius.vertical(top: Radius.circular(24)));

  BoxDecoration _barWith(BorderRadius corners) => BoxDecoration(
    color: bar,
    borderRadius: corners,
    border: isDark ? Border.all(color: edge) : null,
    boxShadow: [
      BoxShadow(
        offset: const Offset(0, 10),
        blurRadius: 26,
        color: isDark ? const Color(0x73000000) : const Color(0x331E225A),
      ),
    ],
  );

  /// The outline of a sheet from the bottom.
  RoundedRectangleBorder get sheetShape => const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.sheet)),
  );
}
