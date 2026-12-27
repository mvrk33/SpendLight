import 'dart:math' as math;

import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../domain/insight_rules.dart';
import '../../domain/month_rules.dart';
import '../../l10n/app_localizations.dart';
import '../drawing.dart';
import '../icons.dart';
import '../lamp_colours.dart';
import '../large_text.dart';
import '../money_format.dart';
import '../money_text.dart';
import '../palette.dart';
import '../surfaces.dart';
import '../text_styles.dart';
import 'chart_parts.dart';

/// Where the money of a month went, as blocks: the more money, the larger. A
/// dashed edge marks bills that are not paid yet.
///
/// Small categories share one block, which opens a list of them below. Where the
/// blocks have no room for their amounts, and with large text, it is a list.
///
/// Give it another key for another month, so that it starts folded again. For a
/// month without any spending it is empty, and the page says so in words.
class MoneyBlocks extends StatefulWidget {
  const MoneyBlocks({
    required this.summary,
    required this.order,
    required this.nameOf,
    required this.iconOf,
    required this.format,
    this.onOpen,
    this.asTable = false,
    super.key,
  });

  final MonthSummary summary;

  /// The user's own order of categories, which settles ties.
  final List<String> order;

  /// Null is spending without a category.
  final String Function(String? id) nameOf;

  final AppIcon Function(String? id) iconOf;
  final MoneyFormat format;
  final ValueChanged<String?>? onOpen;

  /// Every category as a list, for people who prefer to read.
  final bool asTable;

  @override
  State<MoneyBlocks> createState() => _MoneyBlocksState();
}

class _MoneyBlocksState extends State<MoneyBlocks> {
  var _isUnfolded = false;

  MonthSummary get _summary => widget.summary;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final format = widget.format;
    if (format.isHidden) return const HiddenChart();

    Widget row(String? id, {String? note}) => ChartRow(
      widget.nameOf(id),
      format(_summary.byCategory[id]!),
      icon: widget.iconOf(id),
      note:
          note ??
          switch (_summary.openByCategory[id] ?? 0) {
            > 0 && final open => texts.chartPartOpen(format(open)),
            _ => null,
          },
      onTap: widget.onOpen == null ? null : () => widget.onOpen!(id),
    );

    return Material(
      type: MaterialType.transparency,
      child: LayoutBuilder(
        builder: (context, size) {
          final map = widget.asTable || hasLargeText(context)
              ? null
              : _mapFor(context, size.maxWidth);
          final all = CategoryBars.of(_summary, widget.order, isFolded: false);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (map != null) ...[
                map.blocks,
                if (_isUnfolded) ...[
                  if (map.folded.isNotEmpty) const SizedBox(height: 4),
                  for (final id in map.folded) row(id),
                ],
              ] else ...[
                for (final id in all.shown) row(id),
                if (_summary.untracked > 0)
                  ChartRow(
                    texts.lineUntracked,
                    format(_summary.untracked),
                    note: texts.insightsUntracked,
                  ),
              ],
              for (final id in all.negative)
                row(id, note: texts.insightsNegative),
              if (_summary.fixedOpen > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    spacing: 7,
                    children: [
                      if (map != null)
                        ChartKey.dashed(Palette.of(context).link),
                      Expanded(
                        child: MoneyText(
                          texts.chartBillsOpen(format(_summary.fixedOpen)),
                          strong: [format(_summary.fixedOpen)],
                          style: styles.bodySoft,
                        ),
                      ),
                    ],
                  ),
                ),
              if (_summary.paidFromGoals > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: MoneyText(
                    texts.insightsGoals(format(_summary.paidFromGoals)),
                    strong: [format(_summary.paidFromGoals)],
                    style: styles.bodySoft,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  /// With as many blocks as fit, or null when even three do not. Whole names
  /// matter more than the number of blocks, and amounts are never cut off.
  ({Widget blocks, List<String?> folded})? _mapFor(
    BuildContext context,
    double width,
  ) {
    for (final hasNames in const [true, false]) {
      for (var most = 6; most >= 3; most--) {
        final chosen = CategoryBlocks.of(_summary, widget.order, most: most);
        final blocks = _blocksFor(context, chosen);
        if (blocks.isEmpty) {
          return (blocks: const SizedBox.shrink(), folded: const []);
        }
        final plan = _Plan.of(context, blocks, width, hasNames: hasNames);
        if (plan != null) {
          return (blocks: _BlockMap(plan: plan), folded: chosen.folded);
        }
      }
    }
    return null;
  }

  /// Largest first. The rest is the last one whatever its amount, because it
  /// says less than any name.
  List<_Block> _blocksFor(BuildContext context, CategoryBlocks chosen) {
    final texts = Texts.of(context);
    final format = widget.format;
    final total = _summary.billsAndSpending;
    final percent = NumberFormat.percentPattern(
      Localizations.localeOf(context).toString(),
    );
    _Block block(
      _Kind kind,
      String name,
      int amount, {
      String? spoken,
      AppIcon? icon,
      int open = 0,
      VoidCallback? onTap,
      bool? isExpanded,
    }) => _Block(
      kind: kind,
      name: name,
      amount: amount,
      money: format(amount),
      // Money that came back can make one part more than the whole.
      share: amount <= total ? percent.format(amount / total) : null,
      spoken: [
        spoken ?? name,
        format(amount),
        if (open > 0) texts.chartPartOpen(format(open)),
      ].join(', '),
      icon: icon,
      open: open / amount,
      onTap: onTap,
      isExpanded: isExpanded,
    );
    return [
      ...[
        for (final id in chosen.shown)
          block(
            _Kind.category,
            widget.nameOf(id),
            _summary.byCategory[id]!,
            icon: widget.iconOf(id),
            open: _summary.openByCategory[id] ?? 0,
            onTap: widget.onOpen == null ? null : () => widget.onOpen!(id),
          ),
        if (_summary.untracked > 0)
          block(
            _Kind.notLogged,
            texts.chartNotLogged,
            _summary.untracked,
            spoken: texts.lineUntracked,
          ),
      ]..sort((a, b) => b.amount.compareTo(a.amount)),
      if (chosen.folded.isNotEmpty)
        block(
          _Kind.rest,
          texts.chartMore(chosen.folded.length),
          chosen.foldedAmount,
          onTap: () => setState(() => _isUnfolded = !_isUnfolded),
          isExpanded: _isUnfolded,
        ),
    ];
  }
}

enum _Kind { category, notLogged, rest }

class _Block {
  const _Block({
    required this.kind,
    required this.name,
    required this.amount,
    required this.money,
    required this.share,
    required this.spoken,
    required this.icon,
    required this.open,
    required this.onTap,
    required this.isExpanded,
  });

  final _Kind kind;
  final String name;
  final int amount;
  final String money;

  /// Of the whole month, in percent.
  final String? share;
  final String spoken;
  final AppIcon? icon;

  /// The part that is bills nobody has paid yet, from 0 to 1.
  final double open;
  final VoidCallback? onTap;
  final bool? isExpanded;
}

const _gap = 3.0;

/// The biggest block has the start of the map to itself. The others are in rows
/// of one or two beside it.
class _Plan {
  const _Plan({
    required this.first,
    required this.firstWidth,
    required this.rows,
    required this.height,
  });

  final _Block first;
  final double firstWidth;
  final List<({double height, List<({_Block block, double width})> cells})>
  rows;
  final double height;

  /// Null when an amount would have to be cut off or, with [hasNames], a name.
  static _Plan? of(
    BuildContext context,
    List<_Block> blocks,
    double width, {
    required bool hasNames,
  }) {
    final styles = TextStyles.of(context);
    final letters = Lettering.of(context);
    // Text may be up to 1.3 times as large here.
    final height = math.max(180.0, letters.scale(18) * 10);
    if (blocks.length == 1) {
      return _Plan(
        first: blocks.first,
        firstWidth: width,
        rows: const [],
        height: height,
      );
    }

    final rest = blocks.sublist(1);
    final rows = switch (rest.length) {
      4 => [rest.sublist(0, 1), rest.sublist(1, 3), rest.sublist(3)],
      5 => [rest.sublist(0, 1), rest.sublist(1, 3), rest.sublist(3)],
      _ => [
        for (final block in rest) [block],
      ],
    };
    int moneyIn(List<_Block> row) => row.fold(0, (sum, b) => sum + b.amount);
    double needs(_Block block, {required bool isAlone, bool withName = true}) {
      final amount = letters.widthOf(
        block.money,
        _moneyStyle(styles, isSecond: block == rest.first, isAlone: isAlone),
      );
      final name = letters.widthOf(block.name, _nameStyle(styles));
      return 2 * _sidePadding + (withName ? math.max(amount, name) : amount);
    }

    double rowNeeds(List<_Block> row, {bool withNames = true}) => row.fold(
      _gap * (row.length - 1),
      (sum, b) => sum + needs(b, isAlone: row.length == 1, withName: withNames),
    );
    double beside({bool withNames = true}) =>
        rows.map((r) => rowNeeds(r, withNames: withNames)).reduce(math.max);

    final first = blocks.first;
    // Its amount may shrink to three quarters before anything else gives way.
    final firstNeeds = math.max(
      width * 0.3,
      2 * _firstPadding + 0.75 * letters.widthOf(first.money, _firstMoney),
    );
    final room = width - _gap;
    if (firstNeeds + beside(withNames: hasNames) > room) return null;
    final [firstWidth, restWidth] = sizesFor(
      room,
      [first.amount, moneyIn(rest)],
      [firstNeeds, math.min(beside(), room - firstNeeds)],
    );

    final line = letters.lineOf(_nameStyle(styles)) + 1;
    final heights = sizesFor(
      height - _gap * (rows.length - 1),
      [for (final row in rows) moneyIn(row)],
      [
        for (final row in rows)
          math.max(
            48,
            line +
                letters.lineOf(
                  _moneyStyle(
                    styles,
                    isSecond: row.first == rest.first,
                    isAlone: row.length == 1,
                  ),
                ) +
                10,
          ),
      ],
    );
    return _Plan(
      first: first,
      firstWidth: firstWidth,
      rows: [
        for (final (i, row) in rows.indexed)
          (
            height: heights[i],
            cells: [
              for (final (k, size) in sizesFor(
                restWidth - _gap * (row.length - 1),
                [for (final block in row) block.amount],
                [
                  for (final block in row)
                    needs(
                      block,
                      isAlone: row.length == 1,
                      withName: rowNeeds(row) <= restWidth,
                    ),
                ],
              ).indexed)
                (block: row[k], width: size),
            ],
          ),
      ],
      height: height,
    );
  }
}

const _firstPadding = 14.0;
const _sidePadding = 8.5;

TextStyle _nameStyle(TextStyles styles) =>
    styles.rowDetail.copyWith(color: styles.ink);

final _firstMoney = anek(
  25,
  line: 28,
  weight: 600,
  stretch: 110,
  isNumber: true,
);

TextStyle _moneyStyle(
  TextStyles styles, {
  required bool isSecond,
  required bool isAlone,
}) => isSecond
    ? anek(
        19,
        line: 21,
        weight: 600,
        stretch: 104,
        color: styles.ink,
        isNumber: true,
      )
    : isAlone
    ? anek(
        16,
        line: 19,
        weight: 600,
        stretch: 104,
        color: styles.ink,
        isNumber: true,
      )
    : styles.rowMoneySmall;

class _BlockMap extends StatelessWidget {
  const _BlockMap({required this.plan});

  final _Plan plan;

  @override
  Widget build(BuildContext context) {
    const outer = Radius.circular(18);
    const inner = Radius.circular(9);
    final hasRows = plan.rows.isNotEmpty;
    return SizedBox(
      height: plan.height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _gap,
        children: [
          SizedBox(
            width: plan.firstWidth,
            child: _FirstBlock(
              plan.first,
              corners: BorderRadiusDirectional.horizontal(
                start: outer,
                end: hasRows ? inner : outer,
              ),
            ),
          ),
          if (hasRows)
            Expanded(
              child: Column(
                spacing: _gap,
                children: [
                  for (final (r, row) in plan.rows.indexed)
                    Expanded(
                      flex: (row.height * 1000).round(),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: _gap,
                        children: [
                          for (final (c, cell) in row.cells.indexed)
                            Expanded(
                              flex: (cell.width * 1000).round(),
                              child: _SideBlock(
                                cell.block,
                                isSecond: r == 0,
                                isAlone: row.cells.length == 1,
                                corners: BorderRadiusDirectional.only(
                                  topStart: inner,
                                  bottomStart: inner,
                                  topEnd: r == 0 && c == row.cells.length - 1
                                      ? outer
                                      : inner,
                                  bottomEnd:
                                      r == plan.rows.length - 1 &&
                                          c == row.cells.length - 1
                                      ? outer
                                      : inner,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _FirstBlock extends StatelessWidget {
  const _FirstBlock(this.block, {required this.corners});

  final _Block block;
  final BorderRadiusDirectional corners;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final isCategory = block.kind == _Kind.category;
    final ink = isCategory ? const Color(0xFFFFFFFF) : styles.ink;
    return _BlockShape(
      block,
      corners: corners,
      gradient: isCategory
          ? const AngledGradient(165, colors: LampColours.firstBlock)
          : null,
      dashes: ink,
      isFirst: true,
      padding: const EdgeInsets.symmetric(
        horizontal: _firstPadding,
        vertical: 12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (block.icon case final icon?)
                LineIcon(icon, size: 24, color: ink),
              Expanded(
                child: Text(
                  block.share ?? '',
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  style: styles.smallButton.stretched(110).copyWith(color: ink),
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            block.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: styles.label.copyWith(color: ink),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(block.money, style: _firstMoney.copyWith(color: ink)),
          ),
        ],
      ),
    );
  }
}

class _SideBlock extends StatelessWidget {
  const _SideBlock(
    this.block, {
    required this.isSecond,
    required this.isAlone,
    required this.corners,
  });

  final _Block block;
  final bool isSecond;
  final bool isAlone;
  final BorderRadiusDirectional corners;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final palette = Palette.of(context);
    final money = _moneyStyle(styles, isSecond: isSecond, isAlone: isAlone);
    final words = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          block.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _nameStyle(styles),
        ),
        Text(block.money, maxLines: 1, softWrap: false, style: money),
      ],
    );
    return _BlockShape(
      block,
      corners: corners,
      color: isSecond ? palette.secondBlock : palette.middleBlock,
      dashes: palette.link,
      child: LayoutBuilder(
        builder: (context, size) {
          final icon = block.icon;
          const beside = 6 + 24 + 11.0;
          final letters = Lettering.of(context);
          final hasRoom =
              isAlone &&
              size.maxWidth - 2 * _sidePadding - beside >=
                  math.max(
                    letters.widthOf(block.money, money),
                    letters.widthOf(block.name, _nameStyle(styles)),
                  );
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: _sidePadding),
            child: icon == null || !hasRoom
                ? Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: words,
                  )
                : Row(
                    children: [
                      const SizedBox(width: 4),
                      LineIcon(icon, size: 24, color: styles.ink),
                      const SizedBox(width: 11),
                      Expanded(child: words),
                    ],
                  ),
          );
        },
      ),
    );
  }
}

/// The ground, the edge and the touch area of a block. The rest and what was not
/// logged look the same wherever they stand.
class _BlockShape extends StatelessWidget {
  const _BlockShape(
    this.block, {
    required this.corners,
    required this.dashes,
    required this.child,
    this.color,
    this.gradient,
    this.padding = EdgeInsets.zero,
    this.isFirst = false,
  });

  final _Block block;
  final BorderRadiusDirectional corners;
  final Color dashes;
  final Color? color;
  final Gradient? gradient;
  final EdgeInsets padding;

  /// Then its share of the month is said as well.
  final bool isFirst;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final shape = corners.resolve(Directionality.of(context));
    return Semantics(
      container: true,
      button: block.onTap != null,
      expanded: block.isExpanded,
      label: [block.spoken, if (isFirst) ?block.share].join(', '),
      onTap: block.onTap,
      excludeSemantics: true,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: shape,
          gradient: gradient,
          color: switch (block.kind) {
            _ when gradient != null => null,
            _Kind.category => color,
            _Kind.rest => palette.moreBlock,
            _Kind.notLogged => null,
          },
          border: block.kind == _Kind.notLogged
              ? Border.all(color: palette.quiet, width: 1.5)
              : null,
        ),
        child: InkWell(
          onTap: block.onTap,
          borderRadius: shape,
          child: CustomPaint(
            foregroundPainter: block.open <= 0
                ? null
                : _OpenEdge(
                    share: block.open,
                    corners: shape,
                    color: dashes,
                    inset: isFirst ? 5 : 0.75,
                    isRightToLeft:
                        Directionality.of(context) == TextDirection.rtl,
                  ),
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

/// Dashes around the part that is not paid yet, which is all of the block or its
/// end.
class _OpenEdge extends CustomPainter {
  const _OpenEdge({
    required this.share,
    required this.corners,
    required this.color,
    required this.inset,
    required this.isRightToLeft,
  });

  final double share;
  final BorderRadius corners;
  final Color color;

  /// The strong colour of the first block needs the dashes inside of it. On its
  /// edge they look torn.
  final double inset;
  final bool isRightToLeft;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // Long enough to be seen as dashes.
    final width = math.min(math.max(size.width * share, 24.0), size.width);
    canvas
      ..save()
      ..clipRect(
        Rect.fromLTWH(
          isRightToLeft ? 0 : size.width - width,
          0,
          width,
          size.height,
        ),
      );
    drawDashes(
      canvas,
      Path()..addRRect(corners.toRRect(rect).deflate(inset)),
      color,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OpenEdge old) =>
      old.share != share ||
      old.corners != corners ||
      old.color != color ||
      old.inset != inset ||
      old.isRightToLeft != isRightToLeft;
}
