import 'package:material_ui/material_ui.dart';

import 'palette.dart';

/// The three things money is for, as colours of tiles, bars and icons. Never the
/// only sign: a name always stands beside it.
enum MoneyTint {
  need,
  want,
  saving,

  /// None of them, such as cash.
  neutral;

  /// Behind an icon in the colour of [ink].
  Color tile(Palette palette) => switch (this) {
    need => palette.needTile,
    want => palette.wantTile,
    saving => palette.savingTile,
    neutral => palette.field,
  };

  /// For icons and text.
  Color ink(Palette palette) => switch (this) {
    need => palette.needInk,
    want => palette.wantInk,
    saving => palette.savingInk,
    neutral => palette.muted,
  };

  /// For bars and other shapes. Too pale for text.
  Color shape(Palette palette) => switch (this) {
    need => palette.need,
    want => palette.want,
    saving => palette.saving,
    neutral => palette.quiet,
  };
}
