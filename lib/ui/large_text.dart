import 'package:material_ui/material_ui.dart';

/// Whether text is so large that things no longer fit beside each other.
bool hasLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(10) > 13;

/// How large an icon of [size] is beside words. It grows with them, but not as
/// much, or it would look bold.
double iconSizeBeside(BuildContext context, double size) =>
    MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.5).scale(size);

/// How wide [text] is on one line. [scaler] is that of the page, unless the text
/// grows less than others.
double widthOfText(
  BuildContext context,
  String text,
  TextStyle style, {
  TextScaler? scaler,
}) => _measured(
  context,
  text,
  style,
  scaler: scaler,
  read: (painter) => painter.width,
);

/// Whether a name still reads well in [width]: on two lines at most, and without
/// a break inside a word. Where it does not, the amount goes below it.
bool namesFit(
  BuildContext context,
  String name,
  TextStyle style, {
  required double width,
}) =>
    width > 0 &&
    _measured(
      context,
      name,
      style,
      width: width,
      maxLines: 2,
      read: (painter) =>
          !painter.didExceedMaxLines && painter.minIntrinsicWidth <= width,
    );

T _measured<T>(
  BuildContext context,
  String text,
  TextStyle style, {
  required T Function(TextPainter painter) read,
  TextScaler? scaler,
  double width = double.infinity,
  int maxLines = 1,
}) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: Directionality.of(context),
    textScaler: scaler ?? MediaQuery.textScalerOf(context),
    maxLines: maxLines,
  )..layout(maxWidth: width);
  final result = read(painter);
  painter.dispose();
  return result;
}

/// The `scrollPadding` of the last field above a button. The keyboard then leaves
/// the button in sight as well, where the phone has room for both.
EdgeInsets roomForButton(BuildContext context) => EdgeInsets.fromLTRB(
  20,
  20,
  20,
  MediaQuery.heightOf(context) >= 560 && !hasLargeText(context) ? 100 : 20,
);

/// Where the [amount] of a list row goes: at its end, or below the name when the
/// text is large. Beside it, it would squeeze the name to a few letters.
({Widget? subtitle, Widget? trailing}) placeAmount(
  BuildContext context, {
  required Widget amount,
  Widget? subtitle,
}) => !hasLargeText(context)
    ? (subtitle: subtitle, trailing: amount)
    : (
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [?subtitle, amount],
        ),
        trailing: null,
      );
