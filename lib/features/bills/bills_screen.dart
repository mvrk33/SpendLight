import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../../domain/reminder_plan.dart';
import '../../l10n/app_localizations.dart';
import '../../state/pay_bill.dart';
import '../../state/providers.dart';
import '../../state/reminders.dart';
import '../../ui/money_text.dart';
import '../../ui/large_text.dart';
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
    final months = ref.read(monthOffsetProvider.notifier);
    final today = ref.watch(todayProvider);
    final summary = data?.summary(today);
    final reminders = ref.watch(reminderSettingsProvider);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(texts.fixedExpenses, maxLines: 1),
            Semantics(
              liveRegion: true,
              child: Text(
                monthName(context, ref.watch(shownPeriodProvider)),
                style: styles.labelMedium,
                maxLines: 1,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => months.move(-1),
            icon: const Icon(Icons.chevron_left),
            tooltip: texts.previousMonth,
          ),
          IconButton(
            onPressed:
                ref.watch(monthOffsetProvider) <
                    MonthOffsetNotifier.furthestAhead
                ? () => months.move(1)
                : null,
            icon: const Icon(Icons.chevron_right),
            tooltip: texts.nextMonth,
          ),
          const SettingsButton(),
          const SizedBox(width: 4),
        ],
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
                // Asked once, where it matters. Either answer is the last word.
                if ((reminders.value?.isOn ?? false) &&
                    ref.watch(reminderStatusProvider).value?.allowed == false)
                  // For example after moving to a new phone.
                  ListTile(
                    onTap: () => context.push('/settings/reminders'),
                    title: Text(
                      texts.remindersBlocked,
                      style: styles.bodyLarge,
                    ),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                if (reminders.hasValue &&
                    reminders.value == null &&
                    data.fixed.any((item) => item.status == FixedStatus.open))
                  _ReminderOffer(
                    onDeclined: () => ref
                        .read(settingsStoreProvider)
                        .setReminders(const ReminderSettings()),
                  ),
                for (final item in data.fixed)
                  Builder(
                    builder: (context) {
                      final placed = placeAmount(
                        context,
                        subtitle: Text(
                          switch (item.status) {
                                FixedStatus.skipped => texts.skipped,
                                FixedStatus.paid
                                    when item.actual != null &&
                                        item.actual != item.planned =>
                                  texts.paidPlanned(format(item.planned)),
                                FixedStatus.paid => texts.paid,
                                FixedStatus.open when item.dueDate != null =>
                                  item.dueDate! < today
                                      ? texts.wasDue(
                                          shortDate(context, item.dueDate!),
                                        )
                                      : texts.dueOn(
                                          shortDate(context, item.dueDate!),
                                        ),
                                FixedStatus.open => texts.noDueDay,
                              } +
                              (item.fromGoal > 0 &&
                                      item.status != FixedStatus.skipped
                                  ? ', ${texts.fromGoal(format(min(item.fromGoal, item.actual ?? item.planned)))}'
                                  : ''),
                          style: styles.labelMedium,
                        ),
                        amount: MoneyText(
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
                      );
                      return ListTile(
                        onTap: () => context.push('/bills/item/${item.id}'),
                        contentPadding: const EdgeInsets.only(
                          left: 4,
                          right: 16,
                        ),
                        leading: Checkbox(
                          value: item.status == FixedStatus.paid,
                          semanticLabel: texts.markPaid(item.name),
                          onChanged: item.status == FixedStatus.skipped
                              ? null
                              : (paid) async {
                                  HapticFeedback.selectionClick();
                                  final messenger = ScaffoldMessenger.of(
                                    context,
                                  );
                                  if (paid!) {
                                    final when = await whenPaid(
                                      context,
                                      data,
                                      item,
                                      ref.read(todayProvider),
                                    );
                                    if (!when.go) return;
                                    return store.markPaid(
                                      item.id,
                                      paidAt: when.at,
                                    );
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
                        subtitle: placed.subtitle,
                        trailing: placed.trailing,
                      );
                    },
                  ),
                if (data.needsSetup)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    child: FilledButton(
                      onPressed: () => context.push('/new-month'),
                      child: Text(
                        texts.setUpMonth(shortMonthName(context, data.period)),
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

class _ReminderOffer extends StatelessWidget {
  const _ReminderOffer({required this.onDeclined});

  final VoidCallback onDeclined;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(texts.remindersOffer, style: styles.titleMedium),
              Wrap(
                spacing: 8,
                children: [
                  TextButton(
                    onPressed: () => context.push('/settings/reminders'),
                    child: Text(texts.remindersChoose),
                  ),
                  TextButton(
                    onPressed: onDeclined,
                    child: Text(texts.remindersNo),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Divider(),
      ],
    );
  }
}
