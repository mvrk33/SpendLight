import 'package:material_ui/material_ui.dart';

import 'palette.dart';

/// How round things are. Hardly at all: only icons and the picture of a person
/// are circles.
abstract final class Radii {
  static const sheet = 16.0;
  static const card = 12.0;

  /// Lists, the suggestion, and the groups of the settings.
  static const list = 12.0;

  /// The three amounts of the month, and small tiles.
  static const tile = 12.0;

  /// Buttons, chips and keys.
  static const button = 8.0;
  static const key = 10.0;
  static const lockKey = 10.0;
  static const categoryTile = 10.0;
  static const field = 8.0;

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
        side: BorderSide(color: edge),
      );

  ShapeDecoration cardBox({double radius = Radii.card}) => ShapeDecoration(
    color: card,
    shape: cardShape(radius: radius),
  );

  /// The bar with the tabs, over the full width.
  BoxDecoration get barBox => BoxDecoration(
    color: bar,
    border: Border(top: BorderSide(color: edge)),
  );

  /// The outline of a sheet from the bottom.
  RoundedRectangleBorder get sheetShape => const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.sheet)),
  );
}
