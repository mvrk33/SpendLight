/// What the charts have in common: stripes, dashes, keys, and rows that say the
/// same as a chart in words.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../money_text.dart';
import '../palette.dart';
import '../text_styles.dart';

/// Shares [room] out by [parts], but gives none less than its [smallest]. What
/// that takes comes from the others in proportion. The smallest sizes have to
/// fit into the room.
List<double> sizesFor(double room, List<int> parts, List<double> smallest) {
  final raised = <int>{};
  while (true) {
    var left = room;
    var sum = 0;
    for (var i = 0; i < parts.length; i++) {
      raised.contains(i) ? left -= smallest[i] : sum += parts[i];
    }
    final sizes = [
      for (var i = 0; i < parts.length; i++)
        raised.contains(i) ? smallest[i] : left * parts[i] / math.max(sum, 1),
    ];
    final short = [
      for (var i = 0; i < parts.length; i++)
        if (!raised.contains(i) && sizes[i] < smallest[i]) i,
    ];
    if (short.isEmpty) return sizes;
    raised.addAll(short);
  }
}

/// Lays out text the way [Text] would, to measure it or to paint it in a chart.
@immutable
class Lettering {
  const Lettering._(this._scaler, this._direction, this._isBold);

  factory Lettering.of(BuildContext context) => Lettering._(
    MediaQuery.textScalerOf(context),
    Directionality.of(context),
    MediaQuery.boldTextOf(context),
  );

  final TextScaler _scaler;
  final TextDirection _direction;
  final bool _isBold;

  bool get isRightToLeft => _direction == TextDirection.rtl;

  double scale(double size) => _scaler.scale(size);

  double lineOf(TextStyle style) => scale(style.fontSize!) * style.height!;

  /// To be disposed by whoever asks for it.
  TextPainter lay(String text, TextStyle style) => TextPainter(
    text: TextSpan(
      text: text,
      style: _isBold ? style.copyWith(fontWeight: FontWeight.bold) : style,
    ),
    textDirection: _direction,
    textScaler: _scaler,
    maxLines: 1,
  )..layout();

  /// Rounded up, so that a text always fits in the width it asked for.
  double widthOf(String text, TextStyle style) {
    final painter = lay(text, style);
    final width = painter.width.ceilToDouble() + 1;
    painter.dispose();
    return width;
  }

  void paint(Canvas canvas, String text, TextStyle style, Offset at) {
    final painter = lay(text, style)..paint(canvas, at);
    painter.dispose();
  }

  @override
  bool operator ==(Object other) =>
      other is Lettering &&
      other._scaler == _scaler &&
      other._direction == _direction &&
      other._isBold == _isBold;

  @override
  int get hashCode => Object.hash(_scaler, _direction, _isBold);
}

/// Stripes at 45 degrees, [on] pixels of [stripe] and [off] pixels of [ground].
/// One gradient that repeats, so it costs no more than a plain colour.
Paint stripes(
  Offset start, {
  required Color stripe,
  required double on,
  required double off,
  Color ground = const Color(0x00000000),
}) {
  final step = (on + off) / math.sqrt2;
  final turn = on / (on + off);
  return Paint()
    ..shader = ui.Gradient.linear(
      start,
      start + Offset(step, step),
      [stripe, stripe, ground, ground],
      [0, turn, turn, 1],
      TileMode.repeated,
    );
}

/// Draws [path] as dashes. They are stretched a little, so that a closed shape
/// has no broken one where it ends.
void drawDashes(
  Canvas canvas,
  Path path,
  Color color, {
  double width = 1.5,
  double on = 3,
  double off = 3,
}) {
  final dashes = Path();
  for (final line in path.computeMetrics()) {
    final count = math.max(1, (line.length / (on + off)).round());
    final step = line.length / count;
    for (var i = 0; i < count; i++) {
      dashes.addPath(
        line.extractPath(i * step, i * step + step * on / (on + off)),
        Offset.zero,
      );
    }
  }
  canvas.drawPath(
    dashes,
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width,
  );
}

/// The small square that tells what a colour or an outline stands for.
class ChartKey extends StatelessWidget {
  /// A colour of the chart.
  const ChartKey(this.color, {super.key}) : _isDashed = false;

  /// What is planned or not paid yet.
  const ChartKey.dashed(this.color, {super.key}) : _isDashed = true;

  final Color color;
  final bool _isDashed;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(_isDashed ? 13 : 10),
    painter: _KeyPainter(color, isDashed: _isDashed),
  );
}

class _KeyPainter extends CustomPainter {
  const _KeyPainter(this.color, {required this.isDashed});

  final Color color;
  final bool isDashed;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    if (isDashed) {
      final edge = RRect.fromRectAndRadius(
        rect.deflate(0.75),
        const Radius.circular(3.5),
      );
      drawDashes(canvas, Path()..addRRect(edge), color);
    } else {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(3)),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_KeyPainter old) =>
      old.color != color || old.isDashed != isDashed;
}

/// The title of a chart with something small beside it, or below it where there
/// is no room.
class ChartTitle extends StatelessWidget {
  const ChartTitle(this.title, {this.beside, super.key});

  final String title;
  final Widget? beside;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 2,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: TextStyles.of(context).section),
        ),
        ?beside,
      ],
    ),
  );
}

/// A sentence in which the amounts stand out.
class ChartSentence extends StatelessWidget {
  const ChartSentence(this.text, {this.amounts = const [], super.key});

  final String text;

  /// As they are written in [text].
  final List<String> amounts;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final spans = <TextSpan>[];
    var from = 0;
    for (final amount in amounts) {
      final at = text.indexOf(amount, from);
      if (at < 0) continue;
      spans
        ..add(TextSpan(text: text.substring(from, at)))
        ..add(
          TextSpan(
            text: amount,
            style: styles.inText.copyWith(
              fontVariations: const [FontVariation.width(110)],
            ),
          ),
        );
      from = at + amount.length;
    }
    spans.add(TextSpan(text: text.substring(from)));
    return Text.rich(TextSpan(children: spans), style: styles.bodySoft);
  }
}

/// One line of a chart in words: a name and an amount that move under each other
/// when they do not fit, and what there is to say about them.
class ChartRow extends StatelessWidget {
  const ChartRow(
    this.name,
    this.amount, {
    this.note,
    this.icon,
    this.onTap,
    super.key,
  });

  final String name;
  final String amount;
  final String? note;

  /// Its colour and size are set here.
  final Widget? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final palette = Palette.of(context);
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: onTap == null ? 0 : 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              spacing: 12,
              children: [
                if (icon case final icon?)
                  ExcludeSemantics(
                    child: IconTheme.merge(
                      data: IconThemeData(size: 24, color: palette.muted),
                      child: icon,
                    ),
                  ),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: 16,
                        children: [
                          Text(name, style: styles.body),
                          MoneyText(amount, style: styles.fieldMoney),
                        ],
                      ),
                      if (note case final note?)
                        Text(note, style: styles.rowDetail),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// In place of a chart while amounts are hidden, because sizes and their order
/// would give away what the dots hide.
class HiddenChart extends StatelessWidget {
  const HiddenChart({super.key});

  @override
  Widget build(BuildContext context) => Text(
    Texts.of(context).insightsHidden,
    style: TextStyles.of(context).bodySoft,
  );
}
