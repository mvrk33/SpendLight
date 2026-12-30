/// What the charts have in common: titles, keys, and rows that say the same as a
/// chart in words.
library;

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../drawing.dart';
import '../icons.dart';
import '../money_text.dart';
import '../palette.dart';
import '../text_styles.dart';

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

/// One line of a chart in words: a name and an amount that move under each other
/// when they do not fit, and what there is to say about them.
class ChartRow extends StatelessWidget {
  const ChartRow(
    this.name,
    this.amount, {
    this.note,
    this.icon,
    this.colour,
    this.onTap,
    super.key,
  });

  final String name;
  final String amount;
  final String? note;

  final AppIcon? icon;

  /// Of its piece in the chart. Then the icon stands on a tile with an edge in
  /// that colour.
  final Color? colour;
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
                    child: colour == null
                        ? LineIcon(icon, size: 24, color: palette.muted)
                        : DecoratedBox(
                            position: DecorationPosition.foreground,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(13),
                              border: Border.all(color: colour!, width: 2),
                            ),
                            child: IconTile(icon, size: 38),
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
                      if (note case final note? when note.isNotEmpty)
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
