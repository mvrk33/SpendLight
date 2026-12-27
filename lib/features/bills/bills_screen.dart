import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/pay_bill.dart';
import '../../state/providers.dart';
import '../../ui/dates.dart';
import '../../ui/sheet.dart';

/// Every fixed expense of the month being shown.
class BillsScreen extends ConsumerWidget {
  const BillsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final data = ref.watch(shownMonthProvider).value;
    final format = ref.watch(moneyFormatProvider);
    final store = ref.read(ledgerStoreProvider);
    final summary = data?.summary(ref.watch(todayProvider));

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(texts.fixedExpenses, maxLines: 1),
            Text(
              monthName(context, ref.watch(shownPeriodProvider)),
              style: styles.labelMedium,
              maxLines: 1,
            ),
          ],
        ),
      ),
      body: data == null || summary == null
          ? const SizedBox.shrink()
          : ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Text(
                    data.fixed.isEmpty
                        ? texts.fixedNone
                        : texts.fixedPaidOf(
                            format(summary.fixedPaid),
                            format(summary.fixedOpen),
                          ),
                    style: styles.bodyMedium,
                  ),
                ),
                for (final item in data.fixed)
                  ListTile(
                    onTap: () => context.push('/bills/item/${item.id}'),
                    contentPadding: const EdgeInsets.only(left: 4, right: 16),
                    leading: Checkbox(
                      value: item.status == FixedStatus.paid,
                      semanticLabel: texts.markPaid(item.name),
                      onChanged: item.status == FixedStatus.skipped
                          ? null
                          : (paid) async {
                              HapticFeedback.selectionClick();
                              final messenger = ScaffoldMessenger.of(context);
                              if (paid!) {
                                final when = await whenPaid(
                                  context,
                                  data,
                                  item,
                                  ref.read(todayProvider),
                                );
                                if (!when.go) return;
                                return store.markPaid(item.id, paidAt: when.at);
                              }
                              await store.markOpen(item.id);
                              // The amount that was paid goes with it, so
                              // offer it back.
                              showUndo(
                                messenger,
                                texts,
                                texts.markedUnpaid(item.name),
                                () => store.markPaid(
                                  item.id,
                                  actual: item.actual,
                                  paidAt: item.paidAt,
                                ),
                              );
                            },
                    ),
                    title: Text(item.name, style: styles.bodyLarge),
                    subtitle: Text(
                      switch (item.status) {
                            FixedStatus.skipped => texts.skipped,
                            FixedStatus.paid
                                when item.actual != null &&
                                    item.actual != item.planned =>
                              texts.paidPlanned(format(item.planned)),
                            FixedStatus.paid => texts.paid,
                            FixedStatus.open when item.dueDate != null =>
                              texts.dueOn(shortDate(context, item.dueDate!)),
                            FixedStatus.open => texts.noDueDay,
                          } +
                          (item.fromGoal > 0 &&
                                  item.status != FixedStatus.skipped
                              ? ', ${texts.fromGoal(format(min(item.fromGoal, item.actual ?? item.planned)))}'
                              : ''),
                      style: styles.labelMedium,
                    ),
                    trailing: Text(
                      format(
                        item.status == FixedStatus.paid
                            ? item.actual ?? item.planned
                            : item.planned,
                      ),
                      style: styles.bodyLarge!.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                        decoration: item.status == FixedStatus.skipped
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: FilledButton(
                    onPressed: () => context.push('/bills/new'),
                    child: Text(texts.addFixed),
                  ),
                ),
                if (data.copySources.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: TextButton(
                      onPressed: () => context.push('/new-month'),
                      child: Text(texts.copyFromAnother),
                    ),
                  ),
              ],
            ),
    );
  }
}
