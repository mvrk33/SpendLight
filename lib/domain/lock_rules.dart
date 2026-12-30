/// When the app locks, and how long to wait after wrong PINs.
library;

/// The digits of a new PIN, unless the user wants [longPin]. Few are enough: after
/// five wrong ones each further try has to wait, see [waitAfter].
const shortPin = 4;

/// Also what every PIN had until version 1.7.0.
const longPin = 6;

/// Whether the app must ask again after being away.
///
/// A clock that moved backwards also locks, so changing the time is no way in.
bool shouldLock({
  required DateTime leftAt,
  required DateTime now,
  required Duration delay,
}) => now.isBefore(leftAt) || now.difference(leftAt) >= delay;

/// The pause after this many wrong PINs in a row. Long enough to make guessing
/// hopeless, short enough that an owner who mistyped is never locked out for
/// good. Data is never erased because of wrong PINs.
Duration waitAfter(int failures) => switch (failures) {
  < 5 => Duration.zero,
  5 => const Duration(seconds: 30),
  6 => const Duration(minutes: 1),
  7 => const Duration(minutes: 5),
  _ => const Duration(minutes: 15),
};

/// Tries left before the first pause.
int triesLeft(int failures) => failures >= 5 ? 0 : 5 - failures;

/// PINs that anyone would try first.
bool isEasyPin(String pin) {
  final digits = pin.codeUnits;
  bool everyStep(int step) =>
      [for (var i = 1; i < digits.length; i++) digits[i] - digits[i - 1]]
          .every((difference) => difference == step);
  return everyStep(0) ||
      everyStep(1) ||
      everyStep(-1) ||
      // 1212, and the middle row of the keys.
      (pin.length == shortPin && pin.substring(0, 2) == pin.substring(2)) ||
      const {'2580', '0852'}.contains(pin);
}
