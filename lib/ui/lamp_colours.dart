import 'dart:ui' show Color;

/// The colours that are the same in both themes and never follow the choices of
/// the user, because they carry a meaning.
abstract final class LampColours {
  /// Money that is left, in the bar.
  static const left = Color(0xFFFFCB45);

  static const goalsPart = Color(0xFF35B57A);

  /// Money lent to others, or given back to them.
  static const lentPart = Color(0xFFB79AE0);

  /// The expense that is being typed.
  static const thisExpense = Color(0xFFFFFFFF);

  /// The biggest category in Insights, with white text.
  static const firstBlock = Color(0xFF4455D6);
}

/// The sign of the app: a rupee sign with one yellow bar on indigo.
abstract final class SignColours {
  static const ground = Color(0xFF4455D6);
  static const sign = Color(0xFFFFFFFF);
  static const bar = Color(0xFFFFCB45);

  /// The bar while the app is locked.
  static const barOff = Color(0xFFAAB4F2);
}
