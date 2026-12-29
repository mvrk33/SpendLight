import 'dart:math' show min;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/insights.dart';
import '../../state/providers.dart';
import '../../ui/big_amount.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/category_look.dart';
import '../../ui/dates.dart';
import '../../ui/icons.dart';
import '../../ui/list_row.dart';
import '../../ui/money_text.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';

/// What a category is made of in the month Insights shows.
class CategoryMonthSheet extends ConsumerStatefulWidget {
  const CategoryMonthSheet({required this.categoryId, super.key});

  /// Null for spending without a category.
  final String? categoryId;

  @override
  ConsumerState<CategoryMonthSheet> createState() => _CategoryMonthSheetState();
}

class _CategoryMonthSheetState extends ConsumerState<CategoryMonthSheet> {
  /// Expenses shown at first. A sheet builds all of its rows at once.
  static const _few = 20;

  var _isUnfolded = false;

  String? get categoryId => widget.categoryId;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final shown = ref.watch(shownInsightsProvider);
    if (shown == null) return const SizedBox(height: 200);
    final format = ref.watch(moneyFormatProvider);
    final month = shown.month;
    final category = month.categories[categoryId];
    final today = ref.watch(todayProvider);
    final summary = month.summary(today);
    final open = summary.openByCategory[categoryId] ?? 0;
    final bills = [
      for (final bill in month.fixed)
        if (bill.categoryId == categoryId) bill,
    ];
    final entries = [
      for (final entry in month.entries)
        if (entry.kind != EntryKind.income && entry.categoryId == categoryId)
          entry,
    ];

    final isFolded = !_isUnfolded && entries.length > _few;

    Widget rows(String title, List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // One kind alone needs no name.
        if (bills.isNotEmpty && entries.isNotEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(3, 4, 3, 7),
            child: Semantics(
              header: true,
              child: Text(title, style: styles.group),
            ),
          ),
        GroupedList(margin: EdgeInsets.zero, lineStart: 17, children: children),
      ],
    );
    // On top of this sheet, which is there again for the next one. After
    // something was deleted it goes, as it would cover the Undo message.
    VoidCallback opens(String path, Future<Object?> Function() read) =>
        () async {
          if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
          await context.push(path);
          if (!context.mounted || await read() != null) return;
          if (context.mounted) closeSheet(context);
        };
    final store = ref.read(ledgerStoreProvider);

    Widget billRow(FixedItemRow bill) {
      final isSkipped = bill.status == FixedStatus.skipped;
      final amount = bill.actual ?? bill.planned;
      return ListRow(
        padding: _rowPadding,
        title: bill.name,
        details: [
          switch (bill.status) {
            FixedStatus.paid => texts.paid,
            // There can be several of a weekly bill.
            FixedStatus.skipped =>
              month.rhythms.containsKey(bill.seriesId)
                  ? texts.statusSkipped
                  : texts.skipped,
            FixedStatus.open => switch (bill.dueDate) {
              null => texts.statusOpen,
              final due when due < today => texts.wasDue(
                shortDate(context, due),
              ),
              final due => texts.dueOn(shortDate(context, due)),
            },
          },
          if (bill.fromGoal > 0 && !isSkipped)
            texts.fromGoal(format(min(bill.fromGoal, amount))),
        ].join(', '),
        amount: format(isSkipped ? 0 : amount),
        isQuiet: isSkipped,
        onTap: opens('/bills/item/${bill.id}', () => store.fixedItem(bill.id)),
      );
    }

    Widget entryRow(EntryRow entry) {
      final cameBack = entry.kind == EntryKind.moneyBack;
      final day = shortDate(context, entry.day);
      final hasName = cameBack || entry.note.isNotEmpty;
      final details = [
        if (hasName) day,
        if (entry.fromGoal > 0)
          cameBack
              ? texts.intoGoal(format(entry.fromGoal))
              : texts.fromGoal(format(entry.fromGoal)),
      ];
      return ListRow(
        padding: _rowPadding,
        // The category is the title of the sheet already.
        title: cameBack
            ? texts.moneyBack
            : hasName
            ? entry.note
            : day,
        details: details.isEmpty ? null : details.join(', '),
        amount: '${cameBack ? '+' : ''}${format(entry.amount)}',
        onTap: opens(
          cameBack ? '/back/${entry.id}' : '/entry/${entry.id}',
          () => store.entry(entry.id),
        ),
      );
    }

    return SheetBody(
      title: category == null
          ? texts.noCategory
          : categoryName(texts, name: category.name, builtIn: category.builtIn),
      button: MainButton(
        texts.openMonth(shortMonthName(context, month.period)),
        kind: MainButtonKind.outline,
        onPressed: () {
          ref.read(monthOffsetProvider.notifier).show(shown.offset);
          closeSheet(context);
          context.go('/month');
        },
      ),
      children: [
        Row(
          spacing: 14,
          children: [
            IconTile.category(
              categoryIcon(icon: category?.icon, builtIn: category?.builtIn),
              tint: categoryTint(
                bucket: category?.bucket,
                builtIn: category?.builtIn,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(monthName(context, month.period), style: styles.label),
                  BigAmount(
                    summary.byCategory[categoryId] ?? 0,
                    format: format,
                    style: styles.rateMoney,
                  ),
                  if (open > 0)
                    MoneyText(
                      texts.chartPartOpen(format(open)),
                      style: styles.rowDetail,
                    ),
                ],
              ),
            ),
          ],
        ),
        if (bills.isNotEmpty)
          rows(texts.tabBills, [for (final bill in bills) billRow(bill)]),
        if (entries.isNotEmpty)
          rows(texts.spending, [
            for (final entry in isFolded ? entries.take(_few) : entries)
              entryRow(entry),
          ]),
        if (isFolded)
          Center(
            child: LinkButton(
              texts.showAll(entries.length),
              icon: AppIcon.down,
              onPressed: () => setState(() => _isUnfolded = true),
            ),
          ),
      ],
    );
  }

  static const _rowPadding = EdgeInsets.symmetric(horizontal: 17);
}
