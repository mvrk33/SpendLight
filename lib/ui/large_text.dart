import 'dart:math' as math;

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

/// How wide the longest word of [text] is.
double widthOfLongestWord(BuildContext context, String text, TextStyle style) =>
    _measured(
      context,
      text,
      style,
      // With one line at most it would be the whole text.
      maxLines: null,
      read: (painter) => painter.minIntrinsicWidth,
    );

/// Whether each of [names] keeps its words whole when they share [width], with
/// [around] beside each. Where one would not, they stand below each other.
bool shareLine(
  BuildContext context,
  Iterable<String> names,
  TextStyle style, {
  required double width,
  required double around,
}) =>
    !hasLargeText(context) &&
    names.every(
      (name) =>
          widthOfLongestWord(context, name, style) <=
          width / names.length - around,
    );

/// Text that is a little smaller where [width] would break its longest word, which
/// is common in the south of India. Null where all is well. A word that would
/// become too small to read is broken after all.
///
/// With [isOneLine] all of [text] stays on one line where that takes no more than
/// a little smaller letters, as on buttons and in titles.
TextScaler? scalerForWholeWords(
  BuildContext context,
  String text,
  TextStyle style, {
  required double width,
  bool isOneLine = false,
}) {
  final longest =
      (isOneLine
              ? widthOfText(context, text, style)
              : widthOfLongestWord(context, text, style))
          .ceilToDouble();
  if (longest <= width || width <= 0) return null;
  final size = style.fontSize!;
  final usual = MediaQuery.textScalerOf(context).scale(size) / size;
  // A single word of large text can give more before it is hard to read.
  final least = isOneLine ? 0.7 : math.min(0.7, 1.1 / usual);
  return TextScaler.linear(usual * math.max(width / longest, least));
}

/// Makes [child] a little smaller where its place would break the longest word of
/// [text], which it shows in [style].
class WholeWords extends StatelessWidget {
  const WholeWords(
    this.text,
    this.style, {
    required this.child,
    this.isOneLine = false,
    super.key,
  });

  final String text;
  final TextStyle style;
  final Widget child;

  /// See [scalerForWholeWords].
  final bool isOneLine;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scaler = scalerForWholeWords(
        context,
        text,
        style,
        width: box.maxWidth,
        isOneLine: isOneLine,
      );
      return scaler == null
          ? child
          : MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: scaler),
              child: child,
            );
    },
  );
}

/// Whether a name still reads well in [width]: on two lines at most, or on
/// [lines], and without a break inside a word. Where it does not, the amount goes
/// below it.
bool namesFit(
  BuildContext context,
  String name,
  TextStyle style, {
  required double width,
  int lines = 2,
}) =>
    // Measured on its own: once a word is broken, its parts count.
    widthOfLongestWord(context, name, style) <= width &&
    _measured(
      context,
      name,
      style,
      width: width,
      maxLines: lines,
      read: (painter) => !painter.didExceedMaxLines,
    );

T _measured<T>(
  BuildContext context,
  String text,
  TextStyle style, {
  required T Function(TextPainter painter) read,
  TextScaler? scaler,
  double width = double.infinity,
  int? maxLines = 1,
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
