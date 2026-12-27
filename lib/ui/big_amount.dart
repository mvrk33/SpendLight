import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'lamp_colours.dart';
import 'money_format.dart';
import 'surfaces.dart';
import 'text_styles.dart';

/// The one large amount of a page. The currency sign and what comes after the
/// decimal point are smaller, so that the number itself is read first.
///
/// It is never cut off: where it does not fit, it shrinks.
class BigAmount extends StatelessWidget {
  const BigAmount(
    int this.amount, {
    required this.format,
    this.style,
    this.alignment = AlignmentDirectional.centerStart,
    this.isShort = false,
    this.glows = false,
    this.counted = 1,
    super.key,
  }) : typed = null;

  /// The amount that is being typed on the keypad, with `.` for decimals. Shown
  /// also while amounts are hidden, and pale as long as it is empty.
  const BigAmount.typed(
    String this.typed, {
    required this.format,
    this.style,
    this.alignment = Alignment.center,
    super.key,
  }) : amount = null,
       isShort = false,
       glows = false,
       counted = 1;

  final int? amount;
  final String? typed;
  final MoneyFormat format;

  /// `screenMoney` unless given. It becomes at most 1.3 times larger with the
  /// text size of the phone, because it is large already.
  final TextStyle? style;

  /// Where it stands when it had to shrink.
  final AlignmentGeometry alignment;

  /// Leaves out the decimals from a million (ten lakh). Only where a tap shows
  /// the exact amount. A screen reader always says it exactly.
  final bool isShort;

  /// The warm light behind money that is left.
  final bool glows;

  /// From 0 to 1 while the number counts up. A screen reader hears the whole.
  final double counted;

  @override
  Widget build(BuildContext context) {
    final style = this.style ?? TextStyles.of(context).screenMoney;
    final isEmpty = typed?.isEmpty ?? false;
    final (span, spoken) = switch (typed) {
      final typed? => _typedSpan(
        typed,
        isEmpty ? style.copyWith(color: LampColours.emptyAmount) : style,
      ),
      null when format.isHidden => (
        TextSpan(text: hiddenAmount, style: style),
        Texts.of(context).amountHidden,
      ),
      null => (_amountSpan(style), format(amount!)),
    };
    final text = Text.rich(
      span,
      semanticsLabel: spoken,
      textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
      maxLines: 1,
      softWrap: false,
    );
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignment,
      child: glows ? DecoratedBox(decoration: _glow, child: text) : text,
    );
  }

  /// How wide it is at the usual text size before it shrinks, to choose a layout
  /// that has the room.
  double widthIn(BuildContext context) {
    final style = this.style ?? TextStyles.of(context).screenMoney;
    final painter = TextPainter(
      text: format.isHidden
          ? TextSpan(text: hiddenAmount, style: style)
          : _amountSpan(style),
      textDirection: Directionality.of(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  /// Soft and behind the whole number. The shadow of a text would look
  /// different on every phone.
  static final _glow = ShapeDecoration(
    shape: const StadiumBorder(),
    shadows: [
      BoxShadow(
        color: LampColours.numberGlow.withValues(alpha: 0.14),
        blurRadius: blurOf(30),
        spreadRadius: -10,
      ),
    ],
  );

  TextSpan _amountSpan(TextStyle style) {
    final unit = format.wholeUnit;
    final size = amount!.abs();
    final cents = size % unit;
    final counting = (size ~/ unit * counted).floor() * unit + cents;
    return _span(
      amount! < 0 ? '\u2212' : '',
      format.plain(
        isShort && size >= 1000000 * unit ? counting - cents : counting,
      ),
      style,
    );
  }

  (TextSpan, String) _typedSpan(String typed, TextStyle style) {
    final number = format.whileTyping(typed);
    final sign = format.signAround;
    return (_span('', number, style), '${sign.before}$number${sign.after}');
  }

  TextSpan _span(String minus, String number, TextStyle style) {
    final (:before, :after) = format.signAround;
    final point = number.lastIndexOf(format.decimalSeparator);
    final whole = point < 0 ? number : number.substring(0, point);
    // The tight spacing of the digits would push the sign into the first one.
    final sign = style.sign.copyWith(letterSpacing: 0);
    return TextSpan(
      style: style,
      children: [
        if (minus.isNotEmpty) TextSpan(text: minus),
        if (before.isNotEmpty) TextSpan(text: before, style: sign),
        TextSpan(text: whole),
        if (point >= 0)
          TextSpan(text: number.substring(point), style: style.cents),
        if (after.isNotEmpty) TextSpan(text: after, style: sign),
      ],
    );
  }
}
