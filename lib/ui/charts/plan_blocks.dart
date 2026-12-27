import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../lamp_colours.dart';
import '../large_text.dart';
import '../money_format.dart';
import '../palette.dart';
import '../text_styles.dart';
import 'chart_parts.dart';

/// What one goal gets out of the monthly amount.
typedef PlanPart = ({
  String name,
  Widget icon,
  int amount,

  /// It needs more this month than it gets.
  bool isShort,
  VoidCallback? onTap,
});

/// The monthly amount shared out among the goals, in their order. The wider, the
/// more money. Striped is a goal that gets less than it needs.
///
/// It stands in a hero in both themes, below `HeroColours`. With large text it is
/// a list. Goals that get nothing have no block.
class PlanBlocks extends StatelessWidget {
  const PlanBlocks({
    required this.parts,
    required this.format,
    this.unused = 0,
    super.key,
  });

  final List<PlanPart> parts;
  final MoneyFormat format;

  /// Part of the monthly amount that no goal needs.
  final int unused;

  static const _gap = 4.0;
  static const _smallest = 56.0;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final palette = Palette.of(context);
    final shown = [
      for (final part in parts)
        if (part.amount > 0) part,
    ];
    if (shown.isEmpty && unused <= 0) return const SizedBox.shrink();

    if (hasLargeText(context)) {
      return Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final part in shown)
              ChartRow(
                part.name,
                format(part.amount),
                icon: part.icon,
                onTap: part.onTap,
              ),
            if (unused > 0) ChartRow(texts.chartFree, format(unused)),
          ],
        ),
      );
    }

    final letters = Lettering.of(context);
    final money = styles.blockMoney.copyWith(color: PlanColours.ink);
    final isHidden = format.isHidden;
    // At least a finger wide, and wide enough for the amount.
    double needs(String text) =>
        math.max(_smallest, letters.widthOf(text, money) + 8);

    return Material(
      type: MaterialType.transparency,
      child: LayoutBuilder(
        builder: (context, size) {
          double all(Iterable<double> widths) => widths.fold(
            0,
            (sum, width) => sum + width + (sum > 0 ? _gap : 0),
          );
          final free = unused > 0 ? [needs(format(unused))] : const <double>[];
          var count = shown.length;
          List<double> smallest() => [
            for (final part in shown.take(count)) needs(format(part.amount)),
            if (count < shown.length)
              needs(texts.chartMore(shown.length - count)),
            ...free,
          ];
          while (count > 1 && all(smallest()) > size.maxWidth) {
            count--;
          }
          final rest = shown.sublist(count);
          final least = smallest();
          final room = size.maxWidth - _gap * (least.length - 1);
          final widths = sizesFor(
            room,
            [
              // Sizes would give away what the dots hide.
              if (isHidden)
                for (final _ in least) 1
              else ...[
                for (final part in shown.take(count)) part.amount,
                if (rest.isNotEmpty)
                  rest.fold(0, (sum, part) => sum + part.amount),
                if (unused > 0) unused,
              ],
            ],
            // One amount alone may be too long for a very narrow phone. It shrinks.
            all(least) <= size.maxWidth
                ? least
                : [for (final _ in least) room / least.length],
          );
          final height = math.max(50.0, 20 + 1 + letters.lineOf(money) + 10);

          Widget block(
            int index, {
            required String spoken,
            required Widget child,
            bool isShort = false,
            bool isFree = false,
            VoidCallback? onTap,
          }) {
            const outer = Radius.circular(18);
            const inner = Radius.circular(10);
            final corners = BorderRadiusDirectional.horizontal(
              start: index == 0 ? outer : inner,
              end: index == least.length - 1 ? outer : inner,
            ).resolve(Directionality.of(context));
            return Expanded(
              flex: (widths[index] * 1000).round(),
              child: Semantics(
                container: true,
                button: onTap != null,
                label: spoken,
                onTap: onTap,
                excludeSemantics: true,
                child: ClipRRect(
                  borderRadius: corners,
                  child: CustomPaint(
                    painter: _GroundPainter(
                      color: isFree ? palette.track : PlanColours.fill,
                      isStriped: isShort && !isHidden,
                    ),
                    child: InkWell(
                      onTap: onTap,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: child,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }

          Widget words(String amount, Widget above) => Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 1,
            children: [
              SizedBox(height: 20, child: Center(child: above)),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(amount, style: money),
              ),
            ],
          );
          String spoken(String name, int amount) =>
              '$name, ${isHidden ? texts.amountHidden : format(amount)}';

          return SizedBox(
            height: height,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _gap,
              children: [
                for (final (index, part) in shown.take(count).indexed)
                  block(
                    index,
                    spoken: spoken(part.name, part.amount),
                    isShort: part.isShort,
                    onTap: part.onTap,
                    child: words(
                      format(part.amount),
                      IconTheme.merge(
                        data: const IconThemeData(
                          size: 20,
                          color: PlanColours.ink,
                        ),
                        child: part.icon,
                      ),
                    ),
                  ),
                if (rest.isNotEmpty)
                  block(
                    count,
                    spoken: [
                      for (final part in rest) spoken(part.name, part.amount),
                    ].join('. '),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(texts.chartMore(rest.length), style: money),
                      ),
                    ),
                  ),
                if (unused > 0)
                  block(
                    least.length - 1,
                    spoken: spoken(texts.chartFree, unused),
                    isFree: true,
                    child: words(
                      format(unused),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(texts.chartFree, style: styles.rowDetail),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _GroundPainter extends CustomPainter {
  const _GroundPainter({required this.color, required this.isStriped});

  final Color color;
  final bool isStriped;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    Offset.zero & size,
    isStriped
        ? stripes(
            Offset.zero,
            stripe: color,
            ground: PlanColours.stripe,
            on: 5,
            off: 5,
          )
        : (Paint()..color = color),
  );

  @override
  bool shouldRepaint(_GroundPainter old) =>
      old.color != color || old.isStriped != isStriped;
}
