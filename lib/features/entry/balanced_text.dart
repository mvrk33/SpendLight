import 'package:material_ui/material_ui.dart';

/// A sentence whose lines are about as long as each other, so that no word is
/// left alone on the last one.
class BalancedText extends StatelessWidget {
  const BalancedText(
    this.text, {
    required this.style,
    this.maxLines,
    this.isCentred = false,
    super.key,
  });

  final String text;
  final TextStyle style;
  final int? maxLines;

  /// Otherwise it stands at the start.
  final bool isCentred;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: maxLines,
      )..layout(maxWidth: box.maxWidth);
      final lines = painter.computeLineMetrics().length;
      var width = box.maxWidth;
      if (lines > 1 && !painter.didExceedMaxLines) {
        // The least that does not need one more line.
        var least = 0.0;
        while (width - least > 4) {
          final half = (least + width) / 2;
          painter.layout(maxWidth: half);
          final fits =
              !painter.didExceedMaxLines &&
              painter.computeLineMetrics().length <= lines;
          if (fits) {
            width = half;
          } else {
            least = half;
          }
        }
      }
      painter.dispose();
      return Align(
        alignment: isCentred
            ? Alignment.center
            : AlignmentDirectional.centerStart,
        widthFactor: 1,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width),
          child: Text(
            text,
            maxLines: maxLines,
            overflow: maxLines == null ? null : TextOverflow.ellipsis,
            textAlign: isCentred ? TextAlign.center : TextAlign.start,
            style: style,
          ),
        ),
      );
    },
  );
}
