import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../data/stores/ledger_store.dart';
import '../../domain/calendar.dart';
import '../../domain/models.dart';
import '../../domain/month_rules.dart';
import '../../l10n/app_localizations.dart';
import '../../state/month_starter.dart';
import '../../state/pay_bill.dart';
import '../../state/providers.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/category_look.dart';
import '../../ui/coming_up.dart';
import '../../ui/dates.dart';
import '../../ui/icons.dart';
import '../../ui/list_row.dart';
import '../../ui/money_format.dart';
import '../../ui/money_tint.dart';
import '../../ui/section_header.dart';
import '../../ui/sheet.dart';
import 'salary_arrived.dart';

/// "Coming up": the salary while it is not in yet, and the bills that are still
/// to be paid. One tap ticks each of them.
class BillsSection extends ConsumerStatefulWidget {
  const BillsSection({
    required this.data,
    required this.summary,
    required this.hasBills,
    super.key,
  });

  final MonthData data;
  final MonthSummary summary;

  /// Without them only the salary shows, for those who have hidden the bills.
  final bool hasBills;

  static bool hasSalaryTile(MonthData data, MonthSummary summary, Day today) =>
      summary.salaryNotReceived > 0 && data.period.start <= today;

  @override
  ConsumerState<BillsSection> createState() => _BillsSectionState();
}

class _BillsSectionState extends ConsumerState<BillsSection> {
  static const _salary = 'salary';

  /// More would push everything else far down.
  static const _mostRows = 3;

  /// Ticked, and not yet gone from the list.
  final _done = <String>{};

  /// Runs after a tick. The next tile then slides into the same place, and the
  /// second half of a double tap would tick that one too.
  Timer? _justTicked;

  List<FixedItemRow> get _open => [
    if (widget.hasBills)
      for (final item in widget.data.fixed)
        if (item.status == FixedStatus.open) item,
  ];

  /// What gets a tile: of a weekly bill only the next payment, with how many
  /// follow it in this month.
  List<({FixedItemRow item, int more})> get _tiles => [
    if (widget.hasBills)
      for (final bill in widget.data.bills)
        if (bill.next case final next?)
          (
            item: next,
            more:
                bill.payments
                    .where((item) => item.status == FixedStatus.open)
                    .length -
                1,
          ),
  ];

  @override
  void didUpdateWidget(BillsSection old) {
    super.didUpdateWidget(old);
    final open = {for (final item in _open) item.id};
    _done.removeWhere(
      (id) => id == _salary
          ? widget.data.salaryState == SalaryState.received
          : !open.contains(id),
    );
  }

  @override
  void dispose() {
    _justTicked?.cancel();
    super.dispose();
  }

  /// Asks when it happened if that matters, shows the check and saves.
  Future<void> _tick(
    String id, {
    required Future<Moment> Function() ask,
    required Future<void> Function(ScaffoldMessengerState, int? at) save,
  }) async {
    if ((_justTicked?.isActive ?? false) || _done.contains(id)) return;
    _justTicked = Timer(const Duration(milliseconds: 600), () {});
    HapticFeedback.selectionClick();
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final when = await ask();
    if (!when.go) return;
    if (mounted) {
      setState(() => _done.add(id));
      // The tile folds away as it was last drawn, so with its check.
      await WidgetsBinding.instance.endOfFrame;
    }
    try {
      await save(messenger, when.at);
    } on Object {
      if (mounted) setState(() => _done.remove(id));
      messenger.showSnackBar(SnackBar(content: Text(texts.saveFailed)));
    }
  }

  void _pay(FixedItemRow item) {
    final texts = Texts.of(context);
    final store = ref.read(ledgerStoreProvider);
    _tick(
      item.id,
      ask: () => whenPaid(context, widget.data, item, ref.read(todayProvider)),
      save: (messenger, at) async {
        await store.markPaid(item.id, paidAt: at);
        showUndo(
          messenger,
          texts,
          '${item.name}: ${texts.paid}',
          () => store.markOpen(item.id),
        );
      },
    );
  }

  void _arrived() {
    final texts = Texts.of(context);
    final store = ref.read(ledgerStoreProvider);
    final data = widget.data;
    _tick(
      _salary,
      ask: () => whenArrived(context, data, ref.read(todayProvider)),
      save: (messenger, at) => saveSalaryState(
        messenger,
        texts,
        store,
        data,
        SalaryState.received,
        receivedAt: at,
      ),
    );
  }

  Widget _salaryTile(Texts texts, MoneyFormat format) => ComingUpTile(
    key: const ValueKey(_salary),
    icon: AppIcon.wallet,
    tint: MoneyTint.saving,
    name: texts.lineSalary,
    details: widget.data.salaryState == SalaryState.late
        ? texts.salaryNotCounted
        : texts.salaryNotIn,
    amount: format(widget.summary.salaryNotReceived),
    action: texts.salaryIsIn,
    actionLabel: texts.salaryIsInLabel,
    isDone: _done.contains(_salary),
    onAction: _arrived,
    onTap: () => context.push('/salary/status'),
  );

  Widget _billTile(
    Texts texts,
    MoneyFormat format,
    FixedItemRow item, {
    required int more,
  }) {
    final category = widget.data.categories[item.categoryId];
    final isLate =
        item.dueDate != null && item.dueDate! < ref.watch(todayProvider);
    final asksDue = needsDue(
      widget.data,
      item,
      ref.watch(cardDuesProvider).value,
    );
    void askDue() => context.push('/bills/item/${item.id}/due');
    return ComingUpTile(
      key: ValueKey(item.id),
      icon: billIcon(
        item.name,
        icon: category?.icon,
        builtIn: category?.builtIn,
      ),
      tint: categoryTint(bucket: category?.bucket, builtIn: category?.builtIn),
      name: item.name,
      details: switch (item.dueDate) {
        final due? when more > 0 => texts.billMore(
          shortDate(context, due),
          more,
        ),
        _ when asksDue => texts.cardDueAsk,
        final due? when isLate => texts.wasDue(shortDate(context, due)),
        final due? => shortDate(context, due),
        null => texts.dueThisMonth,
      },
      needsYou: isLate || asksDue,
      amount: format(item.planned),
      action: texts.payButton,
      actionLabel: texts.markPaid(item.name),
      isDone: _done.contains(item.id),
      onAction: asksDue ? askDue : () => _pay(item),
      onTap: asksDue ? askDue : () => context.push('/bills/item/${item.id}'),
    );
  }

  /// Says that all is paid, or where to begin.
  Widget _note(Texts texts) {
    final data = widget.data;
    return GroupedList(
      children: [
        data.fixed.isEmpty
            ? ListRow(
                leading: const IconTile(AppIcon.plus, tint: MoneyTint.need),
                title: texts.addBill,
                details: texts.fixedNone,
                onTap: () => context.push(
                  // The list also offers to copy from another month.
                  data.copySources.isEmpty ? '/bills/new' : '/bills',
                ),
              )
            : ListRow(
                leading: const IconTile(AppIcon.check, tint: MoneyTint.saving),
                title: texts.fixedAllPaid,
              ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final format = ref.watch(moneyFormatProvider);
    final today = ref.watch(todayProvider);
    final data = widget.data;
    final open = _tiles;
    final hasSalary = BillsSection.hasSalaryTile(data, widget.summary, today);
    final toStart = widget.hasBills && data.fixed.isEmpty;

    // Beside a long amount the link would move to a line of its own.
    final hasRoom =
        MediaQuery.widthOf(context) >= 350 ||
        widget.summary.fixedOpen < 100000 * format.wholeUnit;

    return TweenAnimationBuilder(
      // What is left to pay counts down after a tick.
      tween: IntTween(end: widget.summary.fixedOpen),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 300),
      builder: (context, toPay, child) => Section(
        header: SectionHeader(
          title: data.period.end > today
              ? texts.comingUp
              : hasSalary || open.isNotEmpty
              ? texts.stillOpen
              : texts.tabBills,
          note: widget.hasBills && toPay > 0 && hasRoom
              ? texts.toPay(format(toPay))
              : null,
          link: widget.hasBills && data.fixed.isNotEmpty
              ? texts.allBills
              : null,
          onLink: () => context.push('/bills'),
        ),
        child: child!,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ComingUpStrip(
            empty: widget.hasBills && !toStart ? _note(texts) : null,
            children: [
              if (hasSalary) _salaryTile(texts, format),
              for (final (:item, :more) in open.take(_mostRows))
                _billTile(texts, format, item, more: more),
            ],
          ),
          if (open.length > _mostRows)
            Center(
              child: LinkButton(
                texts.fixedMore(open.length - _mostRows),
                hasArrow: true,
                onPressed: () => context.push('/bills'),
              ),
            ),
          if (toStart) ...[
            if (hasSalary) const SizedBox(height: 10),
            _note(texts),
          ],
        ],
      ),
    );
  }
}
