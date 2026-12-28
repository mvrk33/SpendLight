import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../data/stores/ledger_store.dart';
import '../../domain/calendar.dart';
import '../../domain/models.dart';
import '../../domain/month_rules.dart';
import '../../domain/reminder_plan.dart';
import '../../l10n/app_localizations.dart';
import '../../state/pay_bill.dart';
import '../../state/providers.dart';
import '../../state/reminders.dart';
import '../../ui/big_amount.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/category_look.dart';
import '../../ui/dates.dart';
import '../../ui/empty_state.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/list_row.dart';
import '../../ui/money_format.dart';
import '../../ui/money_text.dart';
import '../../ui/money_tint.dart';
import '../../ui/section_header.dart';
import '../../ui/sheet.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';
import 'bills_bar.dart';

/// Every bill of the month being shown.
class BillsScreen extends ConsumerStatefulWidget {
  const BillsScreen({super.key});

  @override
  ConsumerState<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends ConsumerState<BillsScreen> {
  /// Stays on the page while another month is read, or everything would vanish
  /// for a moment.
  MonthData? _last;

  Future<void> _setPaid(
    MonthData data,
    FixedItemRow item, {
    required bool isPaid,
  }) async {
    HapticFeedback.selectionClick();
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(ledgerStoreProvider);
    if (isPaid) {
      final when = await whenPaid(context, data, item, ref.read(todayProvider));
      if (!when.go) return;
      return store.markPaid(item.id, paidAt: when.at);
    }
    await store.markOpen(item.id);
    // The amount that was paid goes with it, so offer it back.
    showUndo(
      messenger,
      texts,
      texts.markedUnpaid(item.name),
      () => store.markPaid(item.id, actual: item.actual, paidAt: item.paidAt),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final month = ref.watch(shownMonthProvider);
    if (month.value case final data?) _last = data;
    final period = ref.watch(shownPeriodProvider);
    // What was read before is still right enough. Another month is not.
    if (month.hasError && _last?.period.id != period.id) _last = null;
    final data = _last;
    final format = ref.watch(moneyFormatProvider);
    final months = ref.read(monthOffsetProvider.notifier);
    final today = ref.watch(todayProvider);
    final reminders = ref.watch(reminderSettingsProvider);
    final hasBills = data != null && data.fixed.isNotEmpty;
    // Asked once, where it matters. Either answer is the last word.
    final offersReminders =
        hasBills &&
        reminders.hasValue &&
        reminders.value == null &&
        data.fixed.any((item) => item.status == FixedStatus.open);
    // For example after moving to a new phone.
    final isBlocked =
        (reminders.value?.isOn ?? false) &&
        ref.watch(reminderStatusProvider).value?.allowed == false;

    return HeroPage(
      title: texts.tabBills,
      actions: [
        IconButton(
          onPressed: () => months.move(-1),
          icon: const LineIcon(AppIcon.previous),
          tooltip: texts.previousMonth,
        ),
        IconButton(
          onPressed:
              ref.watch(monthOffsetProvider) < MonthOffsetNotifier.furthestAhead
              ? () => months.move(1)
              : null,
          icon: const LineIcon(AppIcon.next),
          tooltip: texts.nextMonth,
        ),
        const SettingsButton(),
      ],
      hero: hasBills
          ? _Hero(data: data, summary: data.summary(today), format: format)
          : null,
      space: hasBills ? 24 : 12,
      cardGap: 16,
      overlapping: offersReminders
          ? _ReminderOffer(
              onDeclined: () => ref
                  .read(settingsStoreProvider)
                  .setReminders(const ReminderSettings()),
            )
          : null,
      slivers: [
        if (isBlocked) const SliverToBoxAdapter(child: _Blocked()),
        if (month.hasError && data == null)
          SliverToBoxAdapter(
            child: ReadFailed(
              onRetry: () => ref.invalidate(monthDataProvider(period)),
            ),
          ),
        if (data != null && !hasBills)
          SliverToBoxAdapter(child: _NoBills(data: data)),
        if (hasBills) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SectionHeader(
                title: texts.billsCount(data.fixed.length),
                link: texts.addBill,
                linkIcon: AppIcon.plus,
                onLink: () => context.push('/bills/new'),
              ),
            ),
          ),
          SliverGroupedList(
            count: data.fixed.length,
            // The lines start under the names.
            lineStart: _Leading.hasTile(context) ? 106 : 65,
            itemBuilder: (context, index) {
              final item = data.fixed[index];
              return ListRow(
                key: ValueKey(item.id),
                padding: const EdgeInsetsDirectional.only(start: 5, end: 17),
                leading: _Leading(
                  item: item,
                  category: data.categories[item.categoryId],
                  onChanged: item.status == FixedStatus.skipped
                      ? null
                      : (isPaid) => _setPaid(data, item, isPaid: isPaid),
                ),
                title: item.name,
                details: _details(context, item, format, today: today),
                amount: format(
                  item.status == FixedStatus.paid
                      ? item.actual ?? item.planned
                      : item.planned,
                ),
                isQuiet: item.status == FixedStatus.skipped,
                onTap: () => context.push('/bills/item/${item.id}'),
              );
            },
          ),
          if (data.copySources.isNotEmpty)
            SliverToBoxAdapter(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 6, 14, 0),
                  child: LinkButton(
                    texts.copyFromAnother,
                    hasArrow: true,
                    onPressed: () => context.push('/new-month'),
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

String _details(
  BuildContext context,
  FixedItemRow item,
  MoneyFormat format, {
  required Day today,
}) {
  final texts = Texts.of(context);
  final state = switch (item.status) {
    FixedStatus.skipped => texts.skipped,
    FixedStatus.paid when item.actual != null && item.actual != item.planned =>
      texts.paidPlanned(format(item.planned)),
    FixedStatus.paid => texts.paid,
    FixedStatus.open when item.dueDate != null =>
      item.dueDate! < today
          ? texts.wasDue(shortDate(context, item.dueDate!))
          : texts.dueOn(shortDate(context, item.dueDate!)),
    FixedStatus.open => texts.noDueDay,
  };
  if (item.fromGoal <= 0 || item.status == FixedStatus.skipped) return state;
  final fromGoal = min(item.fromGoal, item.actual ?? item.planned);
  return '$state, ${texts.fromGoal(format(fromGoal))}';
}

/// What is still to pay, and a bar with a part for each bill.
class _Hero extends StatelessWidget {
  const _Hero({
    required this.data,
    required this.summary,
    required this.format,
  });

  final MonthData data;
  final MonthSummary summary;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    // Not from the amounts: a bill that a goal pays for takes nothing more from
    // the month, and is still to be paid.
    final hasOpen = data.fixed.any((item) => item.status == FixedStatus.open);
    final isDone =
        !hasOpen && data.fixed.any((item) => item.status == FixedStatus.paid);
    final month = monthName(context, data.period);
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 6, 22, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Read out as one after the month is changed or a bill is ticked.
          Semantics(
            container: true,
            liveRegion: true,
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isDone
                        ? texts.billsAllPaid(month)
                        : hasOpen
                        ? texts.billsOpen(month)
                        : texts.billsNoneOpen(month),
                    style: styles.label,
                  ),
                  BigAmount(
                    isDone ? summary.fixedPaid : summary.fixedOpen,
                    format: format,
                  ),
                  if (summary.fixedPaid < summary.fixed)
                    MoneyText(
                      texts.billsPaidOf(
                        format(summary.fixedPaid),
                        format(summary.fixed),
                      ),
                      strong: [
                        format(summary.fixedPaid),
                        format(summary.fixed),
                      ],
                      style: styles.bodySoft,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          BillsBar(bills: data.input().fixed, isHidden: format.isHidden),
        ],
      ),
    );
  }
}

class _Leading extends StatelessWidget {
  const _Leading({
    required this.item,
    required this.category,
    required this.onChanged,
  });

  final FixedItemRow item;
  final CategoryRow? category;
  final ValueChanged<bool>? onChanged;

  /// Small phones and large text need its room for the name.
  static bool hasTile(BuildContext context) =>
      !hasLargeText(context) && MediaQuery.widthOf(context) >= 350;

  @override
  Widget build(BuildContext context) {
    final check = CheckCircle(
      isOn: item.status == FixedStatus.paid,
      label: Texts.of(context).markPaid(item.name),
      onChanged: onChanged,
    );
    if (!hasTile(context)) return check;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 3,
      children: [
        check,
        IconTile(
          billIcon(item.name, icon: category?.icon, builtIn: category?.builtIn),
          tint: item.status == FixedStatus.skipped
              ? MoneyTint.neutral
              : categoryTint(
                  bucket: category?.bucket,
                  builtIn: category?.builtIn,
                ),
        ),
      ],
    );
  }
}

class _NoBills extends StatelessWidget {
  const _NoBills({required this.data});

  final MonthData data;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    void add() => context.push('/bills/new');
    return Padding(
      padding: const EdgeInsets.only(top: 36),
      child: data.needsSetup
          ? EmptyState(
              icon: AppIcon.repeat,
              title: texts.billsNone(monthName(context, data.period)),
              body: texts.setUpHint(
                shortMonthName(context, data.copySources.first),
              ),
              action: Column(
                spacing: 4,
                children: [
                  FilledButton(
                    onPressed: () => context.push('/new-month'),
                    child: Text(
                      texts.setUpMonth(shortMonthName(context, data.period)),
                    ),
                  ),
                  LinkButton(texts.addBill, icon: AppIcon.plus, onPressed: add),
                ],
              ),
            )
          : EmptyState(
              icon: AppIcon.receipt,
              title: texts.billsNone(monthName(context, data.period)),
              body: texts.fixedNone,
              action: Column(
                spacing: 4,
                children: [
                  FilledButton(onPressed: add, child: Text(texts.addBill)),
                  if (data.copySources.isNotEmpty)
                    LinkButton(
                      texts.copyFromAnother,
                      onPressed: () => context.push('/new-month'),
                    ),
                ],
              ),
            ),
    );
  }
}

class _Blocked extends StatelessWidget {
  const _Blocked();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 14),
    child: SurfaceCard(
      radius: Radii.list,
      padding: const EdgeInsets.all(13),
      onTap: () => context.push('/settings/reminders'),
      child: Row(
        spacing: 12,
        children: [
          const IconTile(AppIcon.bell),
          Expanded(
            child: Text(
              Texts.of(context).remindersBlocked,
              style: TextStyles.of(context).body,
            ),
          ),
          const RowArrow(),
        ],
      ),
    ),
  );
}

class _ReminderOffer extends StatelessWidget {
  const _ReminderOffer({required this.onDeclined});

  final VoidCallback onDeclined;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return SurfaceCard(
      isLit: true,
      radius: Radii.list,
      padding: const EdgeInsets.fromLTRB(13, 13, 13, 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Row(
            spacing: 10,
            children: [
              const IconTile(AppIcon.bell, tint: MoneyTint.need),
              Expanded(
                child: Text(
                  texts.remindersOffer,
                  style: TextStyles.of(context).body
                      .copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 4,
            children: [
              PillButton(
                texts.remindersChoose,
                onPressed: () => context.push('/settings/reminders'),
              ),
              LinkButton(texts.remindersNo, onPressed: onDeclined),
            ],
          ),
        ],
      ),
    );
  }
}
