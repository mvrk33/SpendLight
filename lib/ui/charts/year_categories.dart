import 'dart:math' as math;

import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../domain/year_review.dart';
import '../../l10n/app_localizations.dart';
import '../buttons.dart';
import '../icons.dart';
import '../limit_bar.dart';
import '../money_format.dart';
import '../money_text.dart';
import '../money_tint.dart';
import '../palette.dart';
import '../text_styles.dart';
import 'chart_parts.dart';

/// How a category looks: its name, its icon and what its money is for.
typedef YearCategory = ({String name, AppIcon icon, MoneyTint tint});

/// Where the money of a year went: a bar for each category, the largest first.
/// Beside each bar stands the same in words.
class YearCategories extends StatefulWidget {
  const YearCategories({
    required this.totals,
    required this.order,
    required this.lookOf,
    required this.format,
    this.asTable = false,
    this.most,
    super.key,
  });

  final YearTotals totals;

  /// The user's own order of categories, which settles ties.
  final List<String> order;

  /// Null is spending without a category.
  final YearCategory Function(String? id) lookOf;
  final MoneyFormat format;

  /// Without bars.
  final bool asTable;

  /// On paper, where nothing can be unfolded: the smallest ones share a last row
  /// when there are more than this.
  final int? most;

  @override
  State<YearCategories> createState() => _YearCategoriesState();
}

class _YearCategoriesState extends State<YearCategories> {
  static const _few = 6;

  late var _isUnfolded = widget.most != null;

  @override
  Widget build(BuildContext context) {
    final format = widget.format;
    if (format.isHidden) return const HiddenChart();
    final texts = Texts.of(context);
    final totals = widget.totals;
    final ids = totals.categories(widget.order);
    final cut = widget.most != null && ids.length > widget.most!
        ? widget.most! - 1
        : ids.length;
    final small = ids.sublist(cut);
    final rows = <({YearCategory look, int amount, String? note})>[
      for (final id in ids.take(cut))
        (
          look: widget.lookOf(id),
          amount: totals.byCategory[id]!,
          note: totals.byCategory[id]! < 0 ? texts.insightsNegative : null,
        ),
    ];
    if (totals.untracked > 0) {
      final at = rows.indexWhere((row) => row.amount < totals.untracked);
      rows.insert(at < 0 ? rows.length : at, (
        look: (
          name: texts.lineUntracked,
          icon: AppIcon.search,
          tint: MoneyTint.neutral,
        ),
        amount: totals.untracked,
        note: null,
      ));
    }
    if (small.isNotEmpty) {
      rows.add((
        look: (
          name: texts.chartMore(small.length),
          icon: AppIcon.dots,
          tint: MoneyTint.neutral,
        ),
        amount: totals.inCategories(small),
        note: null,
      ));
    }
    // A button that hides a single row saves nothing.
    final isFolded = !_isUnfolded && rows.length > _few + 1;
    final longest = rows.fold(0, (most, row) => math.max(most, row.amount));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ChartTitle(texts.yearCategories),
        const SizedBox(height: 2),
        for (final row in isFolded ? rows.take(_few) : rows)
          _Bar(
            look: row.look,
            amount: format(row.amount),
            share: _shareOf(context, row.amount, totals.billsAndSpending),
            note: row.note,
            length: widget.asTable || longest <= 0 || row.amount <= 0
                ? null
                : row.amount / longest,
          ),
        if (isFolded)
          Center(
            child: LinkButton(
              texts.showAll(rows.length),
              icon: AppIcon.down,
              onPressed: () => setState(() => _isUnfolded = true),
            ),
          ),
      ],
    );
  }

  /// Money that came back can make one part more than the whole.
  static String? _shareOf(BuildContext context, int amount, int total) =>
      amount <= 0 || amount > total
      ? null
      : NumberFormat.percentPattern(Localizations.localeOf(context).toString())
            .format(amount / total);
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.look,
    required this.amount,
    required this.share,
    required this.note,
    required this.length,
  });

  final YearCategory look;
  final String amount;

  /// Of everything, in percent.
  final String? share;
  final String? note;

  /// From 0 to 1. Null for no bar.
  final double? length;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          spacing: 12,
          children: [
            ExcludeSemantics(
              child: LineIcon(
                look.icon,
                size: 24,
                color: look.tint.ink(Palette.of(context)),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 5,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 16,
                    children: [
                      Text(look.name, style: styles.body),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        children: [
                          if (share case final share?)
                            Text(share, style: styles.rowDetail),
                          MoneyText(amount, style: styles.fieldMoney),
                        ],
                      ),
                    ],
                  ),
                  if (length case final length?)
                    PatternBar(tint: look.tint, share: length),
                  if (note case final note?)
                    Text(note, style: styles.rowDetail),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
