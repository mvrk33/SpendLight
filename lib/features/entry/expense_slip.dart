import 'dart:math' as math;

import 'package:flutter/rendering.dart' show RenderProxyBox;
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/big_amount.dart';
import '../../ui/buttons.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/money_format.dart';
import '../../ui/money_text.dart';
import '../../ui/palette.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';
import '../../ui/theme.dart';

/// One fact of an expense. A tap changes it.
typedef SlipLine = ({String label, String value, VoidCallback? onTap});

/// Something to do with an expense, as a round button.
typedef SlipAction = ({AppIcon icon, String name, VoidCallback? onTap});

/// One amount below the slip, as a bar.
typedef SlipBar = ({String name, int amount, bool isNow});

/// Amounts to compare the expense with, the oldest first.
typedef SlipChart = ({String title, List<SlipBar> bars});

/// An expense that exists, as a paper slip: what it was, its facts, what can be
/// done with it, and what there was like it. The charts share one place, are
/// changed by a swipe or a tap, and take all the height that is left.
class ExpenseSlip extends StatelessWidget {
  const ExpenseSlip({
    required this.icon,
    required this.name,
    required this.when,
    required this.amount,
    required this.format,
    required this.lines,
    required this.actions,
    required this.charts,
    required this.onAmount,
    required this.onDelete,
    this.details,
    this.message,
    super.key,
  });

  final AppIcon icon;
  final String name;
  final String when;
  final int amount;
  final MoneyFormat format;

  /// Such as how much of the bill others owe.
  final String? details;
  final List<SlipLine> lines;
  final List<SlipAction> actions;
  final List<SlipChart> charts;
  final VoidCallback? onAmount;
  final VoidCallback? onDelete;

  /// Why something was not saved.
  final Widget? message;

  static const _picture = 72.0;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final palette = Palette.of(context);
    final styles = TextStyles.of(context);
    // Its own, so that what was changed can be undone from here.
    return AnnotatedRegion(
      value: barIconsFor(palette),
      child: Scaffold(
        backgroundColor: palette.background,
        // At the thumb. Messages stand above it.
        bottomNavigationBar: DecoratedBox(
          decoration: palette.barBox,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              12,
              8,
              12,
              8 + MediaQuery.paddingOf(context).bottom,
            ),
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final action in actions)
                      Expanded(child: _RoundAction(action)),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.maybePop(context),
                      style: IconButton.styleFrom(
                        backgroundColor: palette.card,
                      ),
                      icon: const LineIcon(AppIcon.back),
                      tooltip: MaterialLocalizations.of(context)
                          .closeButtonTooltip,
                    ),
                    Flexible(
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          color: palette.card,
                          shape: const StadiumBorder(),
                        ),
                        child: LinkButton(
                          texts.delete,
                          icon: AppIcon.trash,
                          color: palette.over,
                          start: 14,
                          end: 17,
                          onPressed: onDelete,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) => SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: box.maxHeight),
                      child: IntrinsicHeight(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            16,
                            _picture / 2 + 6,
                            16,
                            14,
                          ),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 480),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                // Alone the slip stands in the middle.
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _slip(context, texts, palette, styles),
                                  if (message case final message?)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 12),
                                      child: message,
                                    ),
                                  if (charts.isNotEmpty) ...[
                                    const SizedBox(height: 14),
                                    Expanded(
                                      child: _Charts(
                                        // Starts at the first again for
                                        // something else.
                                        key: ValueKey(
                                          charts.map((c) => c.title).join(),
                                        ),
                                        charts: charts,
                                        format: format,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _slip(
    BuildContext context,
    Texts texts,
    Palette palette,
    TextStyles styles,
  ) => Stack(
    clipBehavior: Clip.none,
    alignment: Alignment.topCenter,
    children: [
      DecoratedBox(
        decoration: palette.cardBox(radius: 28),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 52, 18, 14),
                child: Column(
                  children: [
                    Text(
                      name,
                      style: styles.section,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Semantics(
                      button: true,
                      hint: texts.entryChange,
                      child: InkWell(
                        onTap: onAmount,
                        borderRadius: BorderRadius.circular(Radii.button),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: BigAmount(
                            amount,
                            format: format,
                            alignment: Alignment.center,
                            style: styles.heroMoney,
                          ),
                        ),
                      ),
                    ),
                    Text(when, style: styles.body, textAlign: TextAlign.center),
                    if (details case final details?)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: MoneyText(
                          details,
                          style: styles.body,
                          textAlign: TextAlign.center,
                        ),
                      ),
                  ],
                ),
              ),
              CustomPaint(
                size: const Size(double.infinity, 22),
                painter: _Tear(line: palette.quiet, ground: palette.background),
              ),
              for (final line in lines) _Line(line),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
      Positioned(
        top: -_picture / 2,
        child: Container(
          width: _picture + 12,
          height: _picture + 12,
          decoration: BoxDecoration(
            color: palette.hero.background,
            shape: BoxShape.circle,
            border: Border.all(color: palette.background, width: 6),
          ),
          alignment: Alignment.center,
          child: ExcludeSemantics(child: IconPicture(icon, size: 44)),
        ),
      ),
    ],
  );
}

/// Where the slip can be torn: a dashed line with a notch at each side.
class _Tear extends CustomPainter {
  const _Tear({required this.line, required this.ground});

  final Color line;
  final Color ground;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final paint = Paint()
      ..color = line.withValues(alpha: 0.5)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (var x = 20.0; x < size.width - 20; x += 10) {
      canvas.drawLine(Offset(x, y), Offset(x + 5, y), paint);
    }
    final notch = Paint()..color = ground;
    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(-1, 0, size.width + 2, size.height))
      ..drawCircle(Offset(-1, y), 11, notch)
      ..drawCircle(Offset(size.width + 1, y), 11, notch)
      ..restore();
  }

  @override
  bool shouldRepaint(_Tear old) => old.line != line || old.ground != ground;
}

class _Line extends StatelessWidget {
  const _Line(this.line);

  final SlipLine line;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final value = Text(
      line.value,
      style: styles.rowTitle,
      textAlign: hasLargeText(context) ? null : TextAlign.end,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
    final label = Text(line.label, style: styles.bodySoft);
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: line.onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 6, 14, 6),
              child: Row(
                spacing: 8,
                children: [
                  if (hasLargeText(context))
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [label, value],
                      ),
                    )
                  else ...[
                    label,
                    Expanded(child: value),
                  ],
                  const LineIcon(AppIcon.next, size: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction(this.action);

  final SlipAction action;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: action.onTap,
          borderRadius: BorderRadius.circular(Radii.card),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: palette.accent,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: LineIcon(
                    action.icon,
                    size: 22,
                    color: palette.onAccent,
                  ),
                ),
                Text(
                  action.name,
                  textAlign: TextAlign.center,
                  style: TextStyles.of(context).categoryName,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One or two charts in one place, as high as there is room.
class _Charts extends StatefulWidget {
  const _Charts({required this.charts, required this.format, super.key});

  final List<SlipChart> charts;
  final MoneyFormat format;

  @override
  State<_Charts> createState() => _ChartsState();
}

class _ChartsState extends State<_Charts> {
  final _pages = PageController();
  var _shown = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _show(int index) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(index);
    } else {
      _pages.animateToPage(
        index,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final charts = widget.charts;
    // On a small phone the page scrolls instead of making it any lower.
    final least = MediaQuery.textScalerOf(context).scale(36) + 90;
    return DecoratedBox(
      decoration: palette.cardBox(),
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 12),
          child: Column(
            children: [
              Row(
                children: [
                  for (final (index, chart) in charts.indexed)
                    Expanded(child: _tab(context, index, chart.title)),
                ],
              ),
              Expanded(
                child: _Least(
                  height: least,
                  child: PageView(
                    controller: _pages,
                    onPageChanged: (index) => setState(() => _shown = index),
                    children: [
                      for (final chart in charts)
                        _Bars(chart.bars, format: widget.format),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, int index, String title) {
    final palette = Palette.of(context);
    final styles = TextStyles.of(context);
    final isAlone = widget.charts.length == 1;
    final isShown = index == _shown;
    return Semantics(
      button: !isAlone,
      header: isAlone,
      selected: isAlone ? null : isShown,
      child: InkWell(
        onTap: isAlone ? null : () => _show(index),
        borderRadius: BorderRadius.circular(Radii.button),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: isShown && !isAlone
                  ? palette.tonal
                  : palette.tonal.withValues(alpha: 0),
              shape: const StadiumBorder(),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: isShown ? styles.rowTitle : styles.bodySoft,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Says how high its child wants to be, which a [PageView] cannot.
class _Least extends SingleChildRenderObjectWidget {
  const _Least({required this.height, required super.child});

  final double height;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderLeast(height);

  @override
  void updateRenderObject(BuildContext context, _RenderLeast renderObject) =>
      renderObject.height = height;
}

class _RenderLeast extends RenderProxyBox {
  _RenderLeast(this._height);

  double _height;
  set height(double value) {
    if (value == _height) return;
    _height = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicHeight(double width) => _height;
  @override
  double computeMaxIntrinsicHeight(double width) => _height;
  @override
  double computeMinIntrinsicWidth(double height) => 0;
  @override
  double computeMaxIntrinsicWidth(double height) => 0;
}

/// Amounts beside each other, each with its name below and what it is above.
class _Bars extends StatelessWidget {
  const _Bars(this.bars, {required this.format});

  final List<SlipBar> bars;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final styles = TextStyles.of(context);
    final most = bars.fold(1, (most, b) => b.amount > most ? b.amount : most);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final bar in bars)
          Expanded(
            child: MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Column(
                  children: [
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, box) {
                          final words = MediaQuery.textScalerOf(context)
                              .scale(18);
                          final room = box.maxHeight - words;
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              SizedBox(
                                height: words,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: MoneyText(
                                    format.roughly(bar.amount),
                                    style: bar.isNow
                                        ? styles.chartNow
                                        : styles.chart,
                                  ),
                                ),
                              ),
                              Container(
                                width: 34,
                                // Nothing spent is still a line.
                                height: math.max(
                                  4,
                                  (room - 3) * bar.amount / most,
                                ),
                                margin: const EdgeInsets.only(top: 3),
                                decoration: BoxDecoration(
                                  color: bar.isNow
                                      ? palette.accent
                                      : Color.lerp(
                                          palette.accent,
                                          palette.card,
                                          0.62,
                                        ),
                                  borderRadius: BorderRadius.circular(9),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      height: MediaQuery.textScalerOf(context).scale(18),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          bar.name,
                          style: bar.isNow ? styles.chartNow : styles.chart,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
