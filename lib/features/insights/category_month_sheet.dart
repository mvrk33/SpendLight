import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/insights.dart';
import '../../state/providers.dart';
import '../../ui/money_text.dart';
import '../../ui/large_text.dart';
import '../../ui/category_look.dart';
import '../../ui/dates.dart';
import '../../ui/sheet.dart';

/// What a category is made of in the month Insights shows.
class CategoryMonthSheet extends ConsumerWidget {
  const CategoryMonthSheet({required this.categoryId, super.key});

  /// Null for spending without a category.
  final String? categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final shown = ref.watch(shownInsightsProvider);
    if (shown == null) return const SizedBox(height: 200);
    final format = ref.watch(moneyFormatProvider);
    final month = shown.month;
    final category = month.categories[categoryId];
    final amount =
        month.summary(ref.watch(todayProvider)).byCategory[categoryId] ?? 0;
    final amounts = styles.bodyLarge!.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SheetTitle(
              category == null
                  ? texts.noCategory
                  : categoryName(
                      texts,
                      name: category.name,
                      builtIn: category.builtIn,
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: MoneyText(
              texts.paceLine(monthName(context, month.period), format(amount)),
              style: styles.bodyLarge,
            ),
          ),
          for (final bill in month.fixed)
            if (bill.categoryId == categoryId)
              Builder(
                builder: (context) {
                  final placed = placeAmount(
                    context,
                    subtitle: MoneyText(
                      [
                        switch (bill.status) {
                          FixedStatus.paid => texts.paid,
                          FixedStatus.skipped => texts.skipped,
                          FixedStatus.open => texts.statusOpen,
                        },
                        if (bill.fromGoal > 0 &&
                            bill.status != FixedStatus.skipped)
                          texts.fromGoal(
                            format(
                              min(bill.fromGoal, bill.actual ?? bill.planned),
                            ),
                          ),
                      ].join(', '),
                      style: styles.labelMedium,
                    ),
                    amount: MoneyText(
                      format(
                        bill.status == FixedStatus.skipped
                            ? 0
                            : bill.actual ?? bill.planned,
                      ),
                      style: amounts,
                    ),
                  );
                  return ListTile(
                    title: Text(bill.name, style: styles.bodyLarge),
                    subtitle: placed.subtitle,
                    trailing: placed.trailing,
                  );
                },
              ),
          for (final entry in month.entries)
            if (entry.kind != EntryKind.income &&
                entry.categoryId == categoryId)
              Builder(
                builder: (context) {
                  final placed = placeAmount(
                    context,
                    subtitle: MoneyText(
                      [
                        shortDate(context, entry.day),
                        if (entry.fromGoal > 0)
                          entry.kind == EntryKind.moneyBack
                              ? texts.intoGoal(format(entry.fromGoal))
                              : texts.fromGoal(format(entry.fromGoal)),
                      ].join(', '),
                      style: styles.labelMedium,
                    ),
                    amount: MoneyText(
                      entry.kind == EntryKind.moneyBack
                          ? '+${format(entry.amount)}'
                          : format(entry.amount),
                      style: amounts,
                    ),
                  );
                  return ListTile(
                    // In place of this sheet, which would cover the Undo message.
                    onTap: () => context.pushReplacement(
                      entry.kind == EntryKind.moneyBack
                          ? '/back/${entry.id}'
                          : '/entry/${entry.id}',
                    ),
                    title: Text(
                      entry.kind == EntryKind.moneyBack
                          ? texts.moneyBack
                          : entry.note.isEmpty
                          ? texts.goalPurchase
                          : entry.note,
                      style: styles.bodyLarge,
                    ),
                    subtitle: placed.subtitle,
                    trailing: placed.trailing,
                  );
                },
              ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () {
                  ref.read(monthOffsetProvider.notifier).show(shown.offset);
                  closeSheet(context);
                  context.go('/month');
                },
                child: Text(
                  texts.openMonth(shortMonthName(context, month.period)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
