import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../data/stores/ledger_store.dart';
import '../../domain/calendar.dart';
import '../../domain/copy_plan.dart';
import '../../domain/models.dart';
import '../../domain/month_rules.dart';
import '../../domain/reminder_plan.dart';
import '../../l10n/app_localizations.dart';
import '../../state/month_hints.dart';
import '../../state/pay_bill.dart';
import '../../state/month_starter.dart';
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
import '../../ui/money_card.dart';
import '../../ui/money_format.dart';
import '../../ui/money_text.dart';
import '../../ui/money_tint.dart';
import '../../ui/palette.dart';
import '../../ui/rhythm_name.dart';
import '../../ui/section_header.dart';
import '../../ui/sheet.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';
import 'bills_bar.dart';
import 'coming_card.dart';
import 'loans_section.dart';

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

  /// Weekly bills whose payments are shown one by one, by their series.
  final _unfolded = <String>{};

  Future<void> _setPaid(
    MonthData data,
    FixedItemRow item, {
    required bool isPaid,
  }) async {
    HapticFeedback.selectionClick();
    if (isPaid && needsDue(data, item, ref.read(cardDuesProvider).value)) {
      await context.push('/bills/item/${item.id}/due');
      return;
    }
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(ledgerStoreProvider);
    int? paidAt;
    if (isPaid) {
      final when = await whenPaid(context, data, item, ref.read(todayProvider));
      if (!when.go) return;
      paidAt = when.at;
    }
    try {
      if (isPaid) return await store.markPaid(item.id, paidAt: paidAt);
      await store.markOpen(item.id);
      // The amount that was paid goes with it, so offer it back.
      showUndo(
        messenger,
        texts,
        texts.markedUnpaid(item.name),
        () => store.markPaid(item.id, actual: item.actual, paidAt: item.paidAt),
      );
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(texts.saveFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final month = ref.watch(shownMonthProvider);
    if (month.value case final data?) _last = data;
    final period = ref.watch(shownPeriodProvider);
    final dues = ref.watch(cardDuesProvider).value;
    // What was read before is still right enough. Another month is not.
    if (month.hasError && _last?.period.id != period.id) _last = null;
    final data = _last;
    final format = ref.watch(moneyFormatProvider);
    final months = ref.read(monthOffsetProvider.notifier);
    final today = ref.watch(todayProvider);
    final reminders = ref.watch(reminderSettingsProvider);
    final hasBills = data != null && data.fixed.isNotEmpty;
    final rows = hasBills ? _rows(data) : const <_BillsRow>[];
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
      title: texts.comingUp,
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
      ],
      // The month in progress has a card with the next days instead.
      hero: hasBills && !data.period.contains(today)
          ? _Hero(data: data, summary: data.summary(today), format: format)
          : null,
      colour: CardColours.bills,
      overlapping: offersReminders
          ? _ReminderOffer(
              onDeclined: () => ref
                  .read(settingsStoreProvider)
                  .setReminders(const ReminderSettings()),
            )
          : null,
      slivers: [
        if (hasBills && data.period.contains(today))
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(top: offersReminders ? 10 : 4),
              child: ComingCard(data: data),
            ),
          ),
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
                title: texts.billsCount(data.bills.length),
                link: texts.addBill,
                linkIcon: AppIcon.plus,
                onLink: () => context.push('/bills/new'),
              ),
            ),
          ),
          SliverGroupedList(
            count: rows.length,
            // The lines start under the names.
            lineStart: _Leading.hasTile(context) ? 106 : 65,
            itemBuilder: (context, index) {
              final (:bill, :item) = rows[index];
              if (item == null) return _together(data, bill, format, today);
              final isPart = bill.isSeveral;
              return ListRow(
                key: ValueKey(item.id),
                padding: const EdgeInsetsDirectional.only(start: 5, end: 17),
                leading: _Leading(
                  item: item,
                  category: data.categories[item.categoryId],
                  label: isPart
                      ? '${item.name}, ${shortDate(context, item.dueDate!)}'
                      : item.name,
                  hasIcon: !isPart,
                  onChanged: item.status == FixedStatus.skipped
                      ? null
                      : (isPaid) => _setPaid(data, item, isPaid: isPaid),
                ),
                title: isPart ? shortDate(context, item.dueDate!) : item.name,
                details: [
                  if (needsDue(data, item, dues))
                    texts.cardDueAsk
                  else
                    _details(
                      context,
                      item,
                      format,
                      today: today,
                      hasDate: !isPart,
                    ),
                  // On one line, wherever that is.
                  if (!isPart)
                    ?bill.rhythm?.nameIn(texts).replaceAll(' ', '\u00A0'),
                ].join(' \u00B7 '),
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
                    onPressed: () =>
                        context.push('/new-month?month=${data.period.id}'),
                  ),
                ),
              ),
            ),
        ],
        if (data != null && !data.needsSetup) _Later(data: data),
        if (data != null) const LoansSection(),
      ],
    );
  }

  /// A row for each bill, and below one that is unfolded its payments.
  List<_BillsRow> _rows(MonthData data) => [
    for (final bill in data.bills)
      if (!bill.isSeveral)
        (bill: bill, item: bill.first)
      else ...[
        (bill: bill, item: null),
        if (_unfolded.contains(bill.first.seriesId))
          for (final item in bill.payments) (bill: bill, item: item),
      ],
  ];

  /// All payments of a weekly bill in one row, which unfolds.
  Widget _together(
    MonthData data,
    MonthBill bill,
    MoneyFormat format,
    Day today,
  ) {
    final texts = Texts.of(context);
    final id = bill.first.seriesId;
    final isUnfolded = _unfolded.contains(id);
    final counted = bill.counted.toList();
    final next = bill.next?.dueDate;
    final item = bill.next ?? bill.payments.last;
    return MergeSemantics(
      key: ValueKey(id),
      child: Semantics(
        expanded: isUnfolded,
        child: ListRow(
          padding: const EdgeInsetsDirectional.only(start: 5, end: 17),
          leading: _Leading(
            item: item,
            category: data.categories[item.categoryId],
            label: item.name,
            unfolded: isUnfolded,
            onChanged: null,
          ),
          title: item.name,
          details: counted.isEmpty
              ? texts.skipped
              : [
                  if ({for (final item in counted) item.planned}.length == 1)
                    texts.billEach(format(counted.first.planned)),
                  texts.billPaidOf(bill.paid, counted.length),
                  if (next != null) texts.billNext(shortDate(context, next)),
                ].join(', '),
          amount: format(bill.total),
          isQuiet: counted.isEmpty,
          onTap: () => setState(
            () => isUnfolded ? _unfolded.remove(id) : _unfolded.add(id),
          ),
        ),
      ),
    );
  }
}

/// Without an item it stands for all payments of the bill together.
typedef _BillsRow = ({MonthBill bill, FixedItemRow? item});

/// What comes after this month, under the month it is in. For each bill the next
/// payment, and here those that do not come every month can be changed or ended.
class _Later extends ConsumerWidget {
  const _Later({required this.data});

  final MonthData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final format = ref.watch(moneyFormatProvider);
    final later =
        <({CopySource bill, Day next})>[
          for (final bill
              in ref.watch(copySourcesProvider(data.period)).value ??
                  const <CopySource>[])
            if (bill.nextFrom(data.period.end) case final next?)
              (bill: bill, next: next),
        ]..sort((a, b) {
          final byDay = a.next.compareTo(b.next);
          return byDay != 0 ? byDay : a.bill.name.compareTo(b.bill.name);
        });
    final calendar = ref.watch(calendarProvider).value;
    if (later.isEmpty || calendar == null) return const SliverToBoxAdapter();
    final months = <Period, List<({CopySource bill, Day next})>>{};
    for (final one in later) {
      final month = calendar.containing(one.next);
      final same = months.keys.where((m) => m.id == month.id).firstOrNull;
      (months[same ?? month] ??= []).add(one);
    }
    String date(Day day) => day.year == data.period.start.year
        ? shortDate(context, day)
        : fullDate(context, day);
    return SliverList.list(
      children: [
        for (final MapEntry(key: month, value: later) in months.entries)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Section(
              header: SectionHeader(
                title: month.label.year == data.period.label.year
                    ? shortMonthName(context, month)
                    : monthName(context, month),
              ),
              child: GroupedList(
                children: [
                  for (final (:bill, :next) in later)
                    ListRow(
                      key: ValueKey(bill.seriesId),
                      leading: IconTile(
                        billIcon(
                          bill.name,
                          icon: data.categories[bill.categoryId]?.icon,
                          builtIn: data.categories[bill.categoryId]?.builtIn,
                        ),
                        tint: MoneyTint.neutral,
                      ),
                      title: bill.name,
                      details:
                          '${bill.rhythm.nameIn(texts)}, '
                          '${texts.billNext(date(next))}',
                      amount: format(bill.planned),
                      onTap: () =>
                          context.push('/bills/series/${bill.seriesId}'),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

String _details(
  BuildContext context,
  FixedItemRow item,
  MoneyFormat format, {
  required Day today,
  bool hasDate = true,
}) {
  final texts = Texts.of(context);
  final state = switch (item.status) {
    // One of a weekly bill has its date beside it.
    FixedStatus.skipped => hasDate ? texts.skipped : texts.statusSkipped,
    FixedStatus.paid when item.actual != null && item.actual != item.planned =>
      texts.paidPlanned(format(item.planned)),
    FixedStatus.paid => texts.paid,
    FixedStatus.open when !hasDate => texts.statusOpen,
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
    required this.label,
    required this.onChanged,
    this.hasIcon = true,
    this.unfolded,
  });

  final FixedItemRow item;
  final CategoryRow? category;

  /// What the check is for.
  final String label;

  /// The payments of a weekly bill stand below its row, which has the icon.
  final bool hasIcon;

  /// Set for a row that unfolds. It has an arrow in place of the check.
  final bool? unfolded;
  final ValueChanged<bool>? onChanged;

  /// Small phones and large text need its room for the name.
  static bool hasTile(BuildContext context) =>
      !hasLargeText(context) && MediaQuery.widthOf(context) >= 350;

  @override
  Widget build(BuildContext context) {
    final check = switch (unfolded) {
      final unfolded? => SizedBox.square(
        dimension: 48,
        child: Center(
          child: LineIcon(
            unfolded ? AppIcon.down : AppIcon.next,
            size: 20,
            color: Palette.of(context).muted,
          ),
        ),
      ),
      null => CheckCircle(
        isOn: item.status == FixedStatus.paid,
        label: Texts.of(context).markPaid(label),
        onChanged: onChanged,
      ),
    };
    if (!hasTile(context)) return check;
    if (!hasIcon) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 3,
        children: [check, const SizedBox(width: 38)],
      );
    }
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
              // A bill can be added on that page. Added from here, it would stop
              // the app from asking for the others.
              action: FilledButton(
                onPressed: () =>
                    context.push('/new-month?month=${data.period.id}'),
                child: Text(
                  texts.setUpMonth(shortMonthName(context, data.period)),
                ),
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
                      onPressed: () =>
                          context.push('/new-month?month=${data.period.id}'),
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
