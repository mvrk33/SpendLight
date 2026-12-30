import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/ledger_store.dart';
import '../../domain/month_rules.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/limits.dart';
import '../../state/providers.dart';
import '../../ui/cards.dart';
import '../../ui/category_look.dart';
import '../../ui/icons.dart';
import '../../ui/limit_bar.dart';
import '../../ui/list_row.dart';
import '../../ui/money_format.dart';
import '../../ui/money_tint.dart';
import '../../ui/section_header.dart';

/// This month's part for goals, or what is missing of it.
class GoalsWaiting extends ConsumerWidget {
  const GoalsWaiting({required this.data, required this.summary, super.key});

  final MonthData data;
  final MonthSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final suggested = ref.watch(goalPlanProvider(data.period))?.suggested ?? 0;
    if (!summary.hasSalary ||
        suggested <= 0 ||
        // Setting more aside than is left would only make the month go over.
        suggested > summary.left) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: GroupedList(
        children: [
          ListRow(
            leading: const IconTile(AppIcon.flag, tint: MoneyTint.saving),
            title: Texts.of(context)
                .goalsWaiting(ref.watch(moneyFormatProvider)(suggested)),
            trailing: const RowArrow(),
            onTap: () => context.push('/goals/set-aside'),
          ),
        ],
      ),
    );
  }
}

/// What the limits still allow, most of all those of the categories.
class LimitsSection extends StatelessWidget {
  const LimitsSection({
    required this.data,
    required this.summary,
    required this.format,
    required this.isNow,
    super.key,
  });

  final MonthData data;
  final MonthSummary summary;
  final MoneyFormat format;

  /// Limits are set from the month in progress on, so only there can they be
  /// changed.
  final bool isNow;

  AppIcon _iconOf(LimitLine line) {
    final category = data.categories[line.categoryId];
    return category != null
        ? categoryIcon(icon: category.icon, builtIn: category.builtIn)
        : line.tint == MoneyTint.want
        ? AppIcon.ticket
        : AppIcon.basket;
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final lines = [
      for (final line in limitLines(texts, data, summary))
        if (line.limit != null && line.tint != MoneyTint.saving) line,
    ];
    if (lines.isEmpty && !isNow) return const SizedBox.shrink();
    return Section(
      header: SectionHeader(
        title: texts.stillSpend,
        link: lines.isEmpty || !isNow ? null : texts.change,
        linkLabel: texts.budgetChange,
        opensPage: false,
        onLink: () => context.push('/budget'),
      ),
      child: lines.isEmpty
          ? GroupedList(
              children: [
                ListRow(
                  leading: const IconTile(AppIcon.flag),
                  title: texts.budgetSet,
                  details: texts.limitsNone,
                  trailing: const RowArrow(),
                  onTap: () => context.push('/budget'),
                ),
              ],
            )
          : SurfaceCard(
              padding: const EdgeInsets.fromLTRB(17, 7, 17, 9),
              child: Column(
                children: [
                  for (final line in lines)
                    LimitBar(
                      name: line.name,
                      amount: line.amount,
                      limit: line.limit,
                      tint: line.tint,
                      canBeOver: line.canBeOver,
                      saysLeft: true,
                      leading: IconTile(_iconOf(line), tint: line.tint),
                      format: format,
                      onTap: !isNow
                          ? null
                          : () => context.push(
                              line.categoryId == null
                                  ? '/budget'
                                  : '/budget/category/${line.categoryId}',
                            ),
                    ),
                ],
              ),
            ),
    );
  }
}
