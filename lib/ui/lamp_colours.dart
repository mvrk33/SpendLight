import 'dart:ui' show Color;

/// The colours that are the same in both themes and never follow the choices of
/// the user, because they carry a meaning or belong to a picture.
abstract final class LampColours {
  /// Along the arc: from its top to its right end.
  static const goldArc = [
    Color(0xFFFFE09A),
    Color(0xFFFFB51F),
    Color(0xFFFFA00F),
  ];

  /// Along the straight bar.
  static const goldBeam = [
    Color(0xFFFFC955),
    Color(0xFFFFB51F),
    Color(0xFFFFA311),
  ];

  /// The light around the gold arc is 16 strokes on top of each other. Stroke
  /// `i` is `arc + 62 - 3.8 * i` wide, with an opacity of `0.006 + 0.0052 * i`.
  static const arcGlow = Color(0xFFFFA51F);

  /// The two shadows that make the straight bar glow. See `goldBeamGlow`.
  static const beamGlow = Color(0xB3FFB01F);
  static const beamGlowWide = Color(0x4DFFA51F);

  /// The round haze behind the gold: centre, at 48 percent, at the rim. Any
  /// larger or stronger and it turns brown.
  static const halo = [Color(0x33FF941F), Color(0x12FF8A1F), Color(0x00FF8A1F)];
  static const haloStops = [0.0, 0.48, 1.0];

  /// The dot in front of what is left on Plan, and its glow.
  static const dot = Color(0xFFFFB51F);
  static const dotGlow = Color(0xFFFFB01F);

  /// The number for money that is left, and the light around it: blur 26 in the
  /// design. Paint it as a soft patch behind the number. The shadow of a text is
  /// blurred in the pixels of the screen, so it differs from phone to phone.
  static const number = Color(0xFFFFFDF9);
  static const numberGlow = Color(0x73FFAB2E);

  /// The pill with the amount for a day.
  static const pill = Color(0x800A102C);
  static const pillEdge = Color(0x66FFC966);
  static const pillText = Color(0xFFFFFBF2);

  /// Bills, along the arc and along the straight bar.
  static const fixedArc = [Color(0xFF5F73A3), Color(0xFF8FA2CC)];
  static const fixedBeam = [Color(0xFF5F73A3), Color(0xFF8C9FC8)];

  /// Spent money is striped at 45 degrees: the stripe, and what is between.
  static const spentStripe = Color(0xFFDCE4F6);
  static const spentGround = Color(0xFF3A4B78);

  static const goalsPart = Color(0xFF1FA585);

  /// Money lent to others, or given back to them.
  static const lentPart = Color(0xFF9A7BC8);

  /// The expense that is being typed.
  static const thisExpense = Color(0xFFFFFFFF);

  /// The amount before anything is typed, and the cursor behind it.
  static const emptyAmount = Color(0xFFAAB6D2);
  static const cursor = Color(0xFFB4C2FF);

  /// The dots for the days around the arc. Past days are at 32 percent, coming
  /// days at 85.
  static const day = Color(0xFFB9C6E6);

  /// The light around the sign of the app on the card about updates. Blue: gold
  /// means money.
  static const signLight = [
    Color(0x8C5B7AF0),
    Color(0x335B7AF0),
    Color(0x005B7AF0),
  ];
  static const signLightStops = [0.0, 0.5, 1.0];

  /// The biggest category in Insights, with white text.
  static const firstBlock = [Color(0xFF5870DE), Color(0xFF3F54B4)];

  /// The light that falls on the corner of a card, and on its edge.
  static const onCard = Color(0x12FFB01F);
  static const onEdge = Color(0xB3FFC355);
  static const afterEdge = Color(0x338EA6E8);
}

/// The month's amount for goals as blocks on Plan.
abstract final class PlanColours {
  static const fill = Color(0xFF1B6660);
  static const ink = Color(0xFFF2FFFB);

  /// Stripes on [fill] for a goal that gets less than it needs.
  static const stripe = Color(0xFF16504F);
}

/// The painted pictures of goals.
abstract final class SceneColours {
  static const goaSky = [
    Color(0xFF141F47),
    Color(0xFF352F74),
    Color(0xFF8C3F8C),
    Color(0xFFF0688F),
  ];
  static const goaSkyStops = [0.0, 0.42, 0.74, 1.0];

  /// The sea ends in [seaEndDark] or [seaEndLight].
  static const sea = Color(0xFF7A3F86);
  static const seaDeep = Color(0xFF2A2558);
  static const seaEndDark = Color(0xFF0B1124);
  static const seaEndLight = Color(0xFF1A2350);

  static const sun = [Color(0xFFFFE3EC), Color(0xFFFF86A9)];
  static const sunHalo = [
    Color(0xD9FF8FB0),
    Color(0x4DFF6F9C),
    Color(0x00FF6F9C),
  ];
  static const sunHaloStops = [0.0, 0.45, 1.0];
  static const target = Color(0xE6FFE3EC);

  static const palm = Color(0xFF0F1836);
  static const hills = Color(0xFF4A2F6C);
  static const boat = Color(0xFFFFFFFF);

  /// The small round pictures, from top to bottom.
  static const rain = [Color(0xFF1F4E8C), Color(0xFF5AA6D8)];
  static const goa = [Color(0xFF3B2E78), Color(0xFFEC5F8E)];
  static const gift = [Color(0xFF4B2A7E), Color(0xFFA24FC0)];
  static const phone = [Color(0xFF14264F), Color(0xFF2C6FA8)];
}

/// The page with the PIN. Always dark.
abstract final class LockColours {
  static const page = [Color(0xFF141F45), Color(0xFF0D1530), Color(0xFF090E1E)];
  static const pageStops = [0.0, 0.55, 1.0];
  static const sky = Color(0xFF26356A);

  /// The haze behind the sign.
  static const glow = [
    Color(0x57FF961F),
    Color(0x1FFF8A1F),
    Color(0x06FF8A1F),
    Color(0x00FF8A1F),
  ];
  static const glowStops = [0.0, 0.35, 0.7, 1.0];

  static const sign = Color(0xFFFFFFFF);
  static const signBar = Color(0xFFFFB51F);

  /// 16 strokes on top of each other, `186 - 8 * i` wide in the units of the
  /// sign, with an opacity of `0.010 + 0.008 * i`.
  static const signGlow = Color(0xFFFF9A1F);

  static const emptyDot = Color(0xFF8E9CBD);
  static const filledDot = Color(0xFFFFFFFF);
  static const dotGlow = Color(0x99FFC466);
}
