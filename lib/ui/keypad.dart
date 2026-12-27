import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'icons.dart';
import 'palette.dart';
import 'surfaces.dart';
import 'text_styles.dart';

/// Digits, an optional decimal key, and delete (`<`).
///
/// Taps between two keys count for the nearer one, so half a gap around the
/// keys belongs to it as well. 11 at both sides then look like 14.
class Keypad extends StatelessWidget {
  const Keypad({
    required this.decimal,
    required this.onPress,
    this.eraseOnLeft = false,
    this.isLow = false,
    this.isForPin = false,
    this.onBiometrics,
    super.key,
  });

  final String? decimal;

  /// Null while nothing can be typed.
  final ValueChanged<String>? onPress;

  /// For the left thumb.
  final bool eraseOnLeft;

  /// The lowest keys on any phone, where the page needs the room for more.
  final bool isLow;

  /// The larger keys of the lock. Only the digits look like keys there.
  final bool isForPin;

  /// Shows a fingerprint in the free corner of a PIN pad.
  final VoidCallback? onBiometrics;

  /// How high all of it is while an amount is typed.
  static double heightIn(BuildContext context, {bool isLow = false}) {
    final share = MediaQuery.sizeOf(context).height / _drawnFor;
    return 4 * (_keyHeight(share, isLow: isLow) + _gap(share, isLow: isLow));
  }

  static double _keyHeight(double share, {required bool isLow}) =>
      isLow ? 46 : (51 * share).clamp(46.0, 51.0);

  static double _gap(double share, {required bool isLow}) =>
      isLow || share < 0.9 ? 5 : 6;

  /// How high the keys of a PIN pad are on a screen of this height. The drawing
  /// is 844 high. Smaller phones get lower keys, so that there is room for the
  /// rest, and a phone on its side the lowest, so that all of them are in sight.
  static double pinKeyHeight(double screen) =>
      screen < 420 ? 48 : (70 * screen / _drawnFor).clamp(56.0, 70.0);

  static const _drawnFor = 844;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final palette = Palette.of(context);
    final styles = TextStyles.of(context);
    final screen = MediaQuery.sizeOf(context).height;
    final share = screen / _drawnFor;
    final gap = isForPin ? 10.0 : _gap(share, isLow: isLow);
    final height = isForPin
        ? pinKeyHeight(screen)
        : _keyHeight(share, isLow: isLow);
    final color = onPress == null ? palette.quiet : palette.ink;
    final style = (isForPin ? styles.lockKeypad : styles.keypad).copyWith(
      color: color,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(isForPin ? Radii.lockKey : Radii.key),
    );

    Widget key({
      required Widget face,
      required VoidCallback? onTap,
      String? label,
      bool isFilled = true,
    }) => Expanded(
      child: Semantics(
        button: true,
        enabled: onTap != null,
        label: label,
        onTap: onTap,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(gap / 2),
            child: Material(
              color: isFilled ? palette.keyFill : Colors.transparent,
              shape: shape,
              child: InkWell(
                onTap: onTap,
                customBorder: shape,
                excludeFromSemantics: true,
                child: SizedBox(
                  height: height,
                  child: Center(
                    child: label == null ? face : ExcludeSemantics(child: face),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    Widget typing(String value) => key(
      face: Text(value == '.' ? decimal! : value, style: style),
      onTap: onPress == null ? null : () => onPress!(value),
    );

    final erase = key(
      face: LineIcon(AppIcon.backspace, size: 26, color: color),
      onTap: onPress == null ? null : () => onPress!('<'),
      label: texts.eraseDigit,
      isFilled: !isForPin,
    );
    final other = decimal != null
        ? typing('.')
        : onBiometrics != null
        ? key(
            face: LineIcon(AppIcon.fingerprint, size: 32, color: palette.ink),
            onTap: onBiometrics,
            label: texts.useBiometrics,
            isFilled: false,
          )
        : const Spacer();

    return MediaQuery.withClampedTextScaling(
      // The digits are large already, and the keys keep their height.
      maxScaleFactor: 1.4,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final row in ['123', '456', '789'])
            _row([for (final digit in row.split('')) typing(digit)]),
          _row([
            if (eraseOnLeft) erase else other,
            typing('0'),
            if (eraseOnLeft) other else erase,
          ]),
        ],
      ),
    );
  }

  /// Digits stand in the same order everywhere, also where text runs from right
  /// to left.
  Widget _row(List<Widget> keys) =>
      Row(textDirection: TextDirection.ltr, children: keys);
}
