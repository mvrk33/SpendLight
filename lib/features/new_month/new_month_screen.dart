import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/ledger_store.dart';
import '../../data/stores/settings_store.dart';
import '../../domain/bill_habits.dart';
import '../../domain/bill_rhythm.dart';
import '../../domain/calendar.dart';
import '../../domain/copy_plan.dart';
import '../../domain/models.dart';
import '../../domain/month_rules.dart';
import '../../domain/monthly_income.dart';
import '../../domain/note_key.dart';
import '../../domain/suggestions.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/month_hints.dart';
import '../../state/month_starter.dart';
import '../../state/pay_bill.dart';
import '../../state/providers.dart';
import '../../state/suggestion_texts.dart';
import '../../state/suggestions.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/category_look.dart';
import '../../ui/dates.dart';
import '../../ui/empty_state.dart';
import '../../ui/goal_field.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/lamp.dart';
import '../../ui/large_text.dart';
import '../../ui/list_row.dart';
import '../../ui/money_format.dart';
import '../../ui/money_text.dart';
import '../../ui/money_tint.dart';
import '../../ui/rhythm_name.dart';
import '../../ui/section_header.dart';
import '../../ui/sheet.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';
import 'amount_sheet.dart';
import 'bill_row.dart';
import 'carry_card.dart';
import 'plan_sum.dart';

/// Plans a month in one go: pick what to copy, see what is left, confirm.
/// Nothing is saved before the button at the bottom.
class NewMonthScreen extends ConsumerStatefulWidget {
  const NewMonthScreen({this.monthId, super.key});

  /// The month to set up. Without it, the one being shown.
  final String? monthId;

  @override
  ConsumerState<NewMonthScreen> createState() => _NewMonthScreenState();
}

class _NewMonthScreenState extends ConsumerState<NewMonthScreen> {
  // The month this was opened for, also if midnight passes meanwhile.
  late final _period = ref.read(periodOfPageProvider(widget.monthId));

  /// For the pages opened from here, which are about the same month.
  late final _month = 'month=${_period.id}';
  Period? _from;
  var _saving = false;

  /// While the question before saving is open. Nothing is saved yet then.
  var _isAsking = false;

  /// Whether bills are added to a month that has some already. Decided when the
  /// page opens: a bill added from here must not change what the button does.
  bool? _isAdding;

  /// Unticked series, and amounts that differ from the month copied from.
  final _skipped = <String>{};
  final _amounts = <String, int>{};

  /// Series whose better amount was taken, with the amount before it.
  final _better = <String, int>{};

  /// What was ticked under "You also paid".
  final _alsoPaid = <String, MonthlyExpense>{};

  /// Unticked bills of those that were typed here.
  final _skippedTyped = <NewBill>{};

  /// Unticked money besides the salary.
  final _skippedIncomes = <String>{};

  /// `carry`, `fresh` or the ID of a goal. Null until chosen. Leaving it open
  /// is allowed: nothing is carried then.
  String? _carry;

  /// Whether this month's part for goals is set aside as well.
  var _setAside = true;

  late final SettingsStore _settings;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _settings = ref.read(settingsStoreProvider);
    _lifecycle = AppLifecycleListener(
      onHide: _keepTyped,
      onShow: () => WidgetsBinding.instance.addPostFrameCallback((_) {
        // Gone when the app locked meanwhile. They are then still needed.
        if (mounted) _settings.setTypedBills(null).ignore();
      }),
    );
    _takeTyped();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// Locking removes this page. Bills somebody saved on it come back afterwards.
  void _keepTyped() {
    final typed = ref.read(typedBillsProvider(_period));
    if (typed.isEmpty || _saving) return;
    // Nobody is there any more to be told if it fails.
    _settings.setTypedBills({
      'month': _period.id,
      'bills': [
        for (final bill in typed)
          {
            'name': bill.name,
            'category': bill.categoryId,
            'planned': bill.planned,
            'dueDay': bill.dueDay,
            if (bill.rhythm case final rhythm? when !rhythm.isOrdinary) ...{
              'repeat': rhythm.repeat.name,
              'every': rhythm.every,
              'firstDue': rhythm.firstDue.toString(),
            },
            'lastDay': bill.lastDay?.toString(),
            'reminder': bill.reminder.name,
            'isOn': !_skippedTyped.contains(bill),
          },
      ],
    }).ignore();
  }

  Future<void> _takeTyped() async {
    try {
      final kept = await _settings.takeTypedBills(_period.id);
      if (kept.isEmpty) return;
      final calendar = await _settings.calendar();
      if (!mounted) return;
      final typed = ref.read(typedBillsProvider(_period).notifier);
      for (final stored in kept) {
        final lastDay = stored['lastDay'] as String?;
        final firstDue = stored['firstDue'] as String?;
        final bill = NewBill(
          _period,
          calendar: calendar,
          name: stored['name']! as String,
          categoryId: stored['category']! as String,
          planned: stored['planned']! as int,
          dueDay: stored['dueDay'] as int?,
          rhythm: firstDue == null
              ? null
              : BillRhythm(
                  BillRepeat.values.byName(stored['repeat']! as String),
                  stored['every']! as int,
                  Day.parse(firstDue),
                  dueDay: stored['dueDay'] as int?,
                ),
          lastDay: lastDay == null ? null : Day.parse(lastDay),
          reminder: BillReminder.values.byName(stored['reminder']! as String),
          isTyped: true,
        );
        if (stored['isOn'] != true) _skippedTyped.add(bill);
        typed.add(bill);
      }
    } on Object {
      // The page works without them.
    }
  }

  int _amountOf(CopyRow row) =>
      _amounts[row.source.seriesId] ?? row.source.planned;

  Future<void> _start(
    MonthData data, {
    required List<CopyRow> copy,
    required List<NewBill> newBills,
    required int? leftover,
    required Map<String, int> setAside,
    required List<MonthlyIncome> incomes,
  }) async {
    if (_saving || _isAsking) return;
    _isAsking = true;
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(ledgerStoreProvider);
    final month = shortMonthName(context, data.period);
    try {
      final carry = _carry;
      final today = ref.read(todayProvider);
      final carryIn = leftover == null || carry == null
          ? null
          : carry == CarryCard.fresh
          ? 0
          : leftover;
      int? setAsideAt;
      if (setAside.values.any((amount) => amount > 0)) {
        final when = await whenGoalMoved(
          context,
          data,
          today,
          GoalMoveKind.setAside,
          carryIn: carryIn,
        );
        if (!when.go || !mounted) return;
        setAsideAt = when.at;
      }
      setState(() => _saving = true);
      final start = await store.startMonth(
        period: data.period,
        copy: [for (final row in copy) (row: row, planned: _amountOf(row))],
        newBills: newBills,
        carry: leftover == null || carryIn == null
            ? null
            : (decidedOn: leftover, carryIn: carryIn),
        setAside: setAside,
        setAsideAt: setAsideAt,
        today: today,
        incomes: incomes,
      );
      // The same page can be open once more below, or a bill for it.
      if (mounted) ref.read(typedBillsProvider(_period).notifier).clear();
      HapticFeedback.lightImpact();
      showUndo(
        messenger,
        texts,
        texts.monthStarted(start.added, month),
        () => store.undoStart(start),
      );
      if (mounted) closeSheet(context);
    } on Object {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(texts.saveFailed)));
    } finally {
      _isAsking = false;
    }
  }

  Future<void> _copyFrom(Period from) async {
    // Read first, so that the page does not become empty in between.
    final sources = copySourcesProvider(from);
    final reading = ref.listenManual(sources, (_, _) {});
    try {
      await ref.read(sources.future);
      if (!mounted) return;
      setState(() {
        _from = from;
        _skipped.clear();
        _amounts.clear();
        _better.clear();
      });
      await WidgetsBinding.instance.endOfFrame;
    } finally {
      reading.close();
    }
  }

  void _edit(
    String name,
    int amount,
    MoneyFormat format,
    ValueChanged<int> onSave,
  ) => showAmountSheet(
    context,
    name: name,
    amount: amount,
    format: format,
    onSave: (amount) {
      if (mounted) setState(() => onSave(amount));
    },
  );

  Future<void> _stopSuggestions() async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final undo = await ref.read(suggestionActionsProvider).stop({
        SuggestionKind.amounts,
        SuggestionKind.monthly,
      });
      showUndo(messenger, texts, texts.suggestionsStopped, undo);
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(texts.saveFailed)));
    }
  }

  /// What was offered for a bill, for as long as it can be taken or taken back.
  Offer? _offerFor(CopyRow row, BetterAmount? better, MoneyFormat format) {
    if (better == null) return null;
    final id = row.source.seriesId;
    final (:chip, :reason) = betterAmountText(
      context,
      better,
      format,
      to: _period,
    );
    if (_better[id] case final before?) {
      return Offer(
        action: Texts.of(context).undo,
        reason: reason,
        onTap: () => setState(() {
          _amounts[id] = before;
          _better.remove(id);
        }),
      );
    }
    final amount = _amountOf(row);
    if (amount == better.amount) return null;
    return Offer(
      action: chip,
      reason: reason,
      onTap: () => setState(() {
        _better[id] = amount;
        _amounts[id] = better.amount;
      }),
    );
  }

  /// Empty for the moment that reading takes, or with a way to try again.
  Widget _waiting(String title, VoidCallback? onRetry) => HeroPage(
    title: title,
    slivers: [
      if (onRetry != null)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 36),
            child: ReadFailed(onRetry: onRetry),
          ),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final reading = ref.watch(monthDataProvider(_period));
    final data = reading.value;
    final calendar = ref.watch(calendarProvider).value;
    final format = ref.watch(moneyFormatProvider);
    final today = ref.watch(todayProvider);
    final typed = ref.watch(typedBillsProvider(_period));
    final month = shortMonthName(context, _period);
    final title = texts.newMonthTitle(month);
    if (data == null || calendar == null) {
      return _waiting(
        title,
        reading.hasError
            ? () => ref.invalidate(monthDataProvider(_period))
            : null,
      );
    }
    if (data.copySources.isEmpty) {
      return HeroPage(
        title: title,
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 36),
              child: EmptyState(
                icon: AppIcon.receipt,
                title: texts.billsToCopy(0),
                body: texts.fixedNone,
                action: FilledButton(
                  onPressed: () => context.push('/bills/new?$_month'),
                  child: Text(texts.addBill),
                ),
              ),
            ),
          ),
        ],
      );
    }

    final from = _from ?? data.copySources.first;
    final readingSources = ref.watch(copySourcesProvider(from));
    final readingGoals = ref.watch(goalsProvider(data.period));
    final sources = readingSources.value;
    final goals = readingGoals.value;
    if (sources == null || goals == null) {
      return _waiting(
        title,
        readingSources.hasError || readingGoals.hasError
            ? () => ref
                ..invalidate(copySourcesProvider(from))
                ..invalidate(goalsProvider(data.period))
            : null,
      );
    }
    final isAdding = _isAdding ??= data.isSetUp || data.fixed.isNotEmpty;

    final plan = CopyPlan.of(
      from: sources,
      to: data.period,
      calendar: calendar,
      existing: {for (final item in data.fixed) item.seriesId},
    );
    final ready = plan.ready.toList();
    final chosen = [
      for (final row in ready)
        if (!_skipped.contains(row.source.seriesId)) row,
    ];
    final copying = (from: from, to: data.period);
    final payments = ref.watch(billPaymentsProvider(copying)).value;
    final typedOn = [
      for (final bill in typed)
        if (!_skippedTyped.contains(bill)) bill,
    ];
    final typedNames = {for (final bill in typedOn) noteKey(bill.name)};
    final names = {
      ...typedNames,
      for (final item in data.fixed) noteKey(item.name),
      for (final source in sources) noteKey(source.name),
    };
    // What is ticked stays, also when no more of these are wanted. Not once it
    // is a bill in one of the lists, or it would count twice.
    final alsoPaid = {
      for (final expense in ref.watch(alsoPaidProvider(copying)))
        if (!typedNames.contains(noteKey(expense.label))) expense.key: expense,
      for (final MapEntry(:key, value: expense) in _alsoPaid.entries)
        if (!names.contains(noteKey(expense.label))) key: expense,
    };
    final newBills = [
      ...typedOn,
      for (final expense in alsoPaid.values)
        if (_alsoPaid.containsKey(expense.key))
          expense.billIn(data.period, calendar),
    ];
    final better = {
      if (payments != null)
        for (final row in ready)
          row.source.seriesId: betterAmount(
            row,
            paid: payments[row.source.seriesId] ?? const [],
            to: data.period,
          ),
    };

    // Once the month is set up, the Month screen asks this instead.
    final leftover = data.isSetUp ? null : data.undecidedCarry(today);
    // Those that came already are among the entries.
    final came = {
      for (final entry in data.entries)
        if (entry.kind == EntryKind.income) noteKey(entry.note),
    };
    final incomes = [
      for (final income
          in ref.watch(monthlyIncomesProvider).value ?? const <MonthlyIncome>[])
        if (!data.isSetUp && !came.contains(income.key)) income,
    ];
    final incomesOn = [
      for (final income in incomes)
        if (!_skippedIncomes.contains(income.key)) income,
    ];
    MonthSummary summaryWith(int setAside) => data.summary(
      today,
      incomes: incomesOn,
      setAside: setAside,
      carryIn: leftover == null || _carry == null
          ? null
          : (_carry == CarryCard.fresh ? 0 : leftover),
      adding: [
        for (final row in chosen)
          for (final _ in row.dueDates)
            FixedItem(
              id: row.source.seriesId,
              name: row.source.name,
              planned: _amountOf(row),
            ),
        for (final bill in newBills)
          for (final _ in bill.dueDates)
            FixedItem(id: bill.name, name: bill.name, planned: bill.planned),
      ],
    );
    // A leftover that changed was mostly dealt with before.
    final toGoal =
        leftover != null && leftover > 0 && data.carryDecidedOn == null
        ? openGoals(goals).take(3).toList()
        : const <GoalChoice>[];
    final extra = {
      for (final goal in toGoal)
        if (goal.id == _carry) goal.id: leftover!,
    };
    final afterExtra = summaryWith(extra.values.fold(0, (a, b) => a + b));
    // Only for the month in progress. Before that the money is not there yet,
    // and once it is set up the Month screen offers it.
    final suggested = {
      if (!data.isSetUp && data.period.contains(today))
        for (final share in planGoals(
          plannedGoals(goals, extra: extra),
          data,
          calendar,
          afterExtra,
          exponent: format.exponent,
        ).shares)
          if (share.suggested > 0) share.id: share.suggested,
    };
    // Setting more aside than is left would only make the month go over.
    if (suggested.values.fold(0, (a, b) => a + b) > afterExtra.left) {
      suggested.clear();
    }
    final setAside = {
      for (final id in {...extra.keys, if (_setAside) ...suggested.keys})
        id: (extra[id] ?? 0) + (_setAside ? suggested[id] ?? 0 : 0),
    };
    // Only what came every month says what is free from now on.
    String namesOf(Iterable<CopyRow> rows) =>
        rows.map((row) => row.source.name).join(', ');
    final ended = namesOf(plan.ended.where((row) => row.source.isMonthly));
    final endedOthers = namesOf(
      plan.ended.where((row) => !row.source.isMonthly),
    );
    final summary = summaryWith(setAside.values.fold(0, (a, b) => a + b));
    final count = chosen.length + newBills.length;
    final hasOffers =
        alsoPaid.isNotEmpty ||
        better.values.any(
          (offer) => offer != null && offer.reason != AmountReason.lastPaid,
        );
    final previous = shortMonthName(context, calendar.before(data.period));

    final hasRoom = _FromMonth.fitsBeside(context, title: title, from: from);
    final canChange = data.copySources.length > 1;
    Widget sourceMenu(Widget child) => _SourceMenu(
      sources: data.copySources,
      chosen: from,
      onChosen: _copyFrom,
      child: child,
    );

    return HeroPage(
      title: title,
      actions: [
        if (hasRoom)
          canChange
              ? sourceMenu(_FromMonth(from, canChange: true))
              : _FromMonth(from, canChange: false),
      ],
      hero: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Lamp.plan(
            summary: summary,
            format: format,
            label: summary.isOver
                ? texts.shortAfterSetup
                : texts.leftAfterSetup(month),
            onAddSalary: () => context.push('/salary?$_month'),
          ),
          if (summary.hasSalary)
            PlanSum(
              summary: summary,
              format: format,
              previousMonth: previous,
              onSalary: () => context.push('/salary?$_month'),
            ),
        ],
      ),
      // The button for the salary needs more room below it than a line of text.
      space: summary.hasSalary ? 10 : 24,
      folded: summary.hasSalary
          ? FoldedLamp(summary: summary, format: format)
          : null,
      overlapping: leftover == null
          ? null
          : CarryCard(
              title: leftover > 0
                  ? texts.endedLeft(previous, format(leftover))
                  : texts.endedOver(previous, format(-leftover)),
              amount: format(leftover.abs()),
              choices: [
                (
                  CarryCard.carry,
                  leftover > 0
                      ? texts.carryLeft(month)
                      : texts.carryOver(month),
                ),
                for (final goal in toGoal)
                  (goal.id, texts.leftToGoal(goal.name)),
                (CarryCard.fresh, texts.carryFresh),
              ],
              chosen: _carry,
              onChosen: (carry) => setState(() => _carry = carry),
            ),
      footer: MainButton(
        // Without a bill there is nothing to add, but the month can still begin.
        isAdding && (data.isSetUp || count > 0)
            ? texts.addCount(count)
            : texts.startMonth(month),
        height: 56,
        onPressed: _saving || (data.isSetUp && count == 0)
            ? null
            : () => _start(
                data,
                copy: chosen,
                newBills: newBills,
                leftover: leftover,
                setAside: setAside,
                incomes: incomesOn,
              ),
      ),
      slivers: [
        SliverList.list(
          children: [
            if (!hasRoom && canChange)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: sourceMenu(
                  GroupedList(
                    children: [
                      SettingRow(
                        icon: AppIcon.calendar,
                        title: texts.copyFrom,
                        value: monthName(context, from),
                        // The menu around it takes the tap.
                        onTap: null,
                      ),
                    ],
                  ),
                ),
              ),
            if (incomes.isNotEmpty)
              _section(
                header: SectionHeader(title: texts.extraIncome),
                rows: [
                  for (final income in incomes)
                    BillRow(
                      key: ValueKey('income ${income.key}'),
                      name: income.name.isEmpty
                          ? texts.extraIncome
                          : income.name,
                      details: shortDate(context, income.dayIn(data.period)),
                      icon: AppIcon.incoming,
                      tint: MoneyTint.saving,
                      amount: format(income.amount),
                      isOn: !_skippedIncomes.contains(income.key),
                      onChanged: (isOn) => setState(
                        () => isOn
                            ? _skippedIncomes.remove(income.key)
                            : _skippedIncomes.add(income.key),
                      ),
                    ),
                ],
              ),
            // What the month has already says enough when all of it was copied.
            if (ready.isNotEmpty || data.fixed.isEmpty)
              _section(
                header: SectionHeader(
                  title: chosen.isEmpty || chosen.length == ready.length
                      ? texts.billsToCopy(ready.length)
                      : texts.billsToCopySome(chosen.length, ready.length),
                  link: ready.length < 2
                      ? null
                      : chosen.length == ready.length
                      ? texts.selectNone
                      : texts.selectAll,
                  opensPage: false,
                  onLink: () => setState(
                    () => chosen.length == ready.length
                        ? _skipped.addAll(ready.map((r) => r.source.seriesId))
                        : _skipped.clear(),
                  ),
                ),
                rows: [
                  for (final row in ready)
                    _copyRow(
                      data,
                      row,
                      format,
                      offer: _offerFor(
                        row,
                        better[row.source.seriesId],
                        format,
                      ),
                    ),
                ],
              ),
            if (data.fixed.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Section(
                  header: SectionHeader(title: texts.billsAlready(month)),
                  child: GroupedList(
                    children: [
                      for (final bill in data.bills)
                        _savedRow(data, bill, format),
                    ],
                  ),
                ),
              ),
            if (typed.isNotEmpty)
              _section(
                header: SectionHeader(title: texts.billsNew(month)),
                rows: [
                  for (final bill in typed)
                    BillRow(
                      key: ObjectKey(bill),
                      name: bill.name,
                      details: _when(
                        bill.dueDates,
                        bill.rhythm,
                        bill.planned,
                        format,
                      ),
                      icon: _iconOf(data, bill.name, bill.categoryId),
                      tint: _tintOf(data, bill.categoryId),
                      amount: format(bill.planned),
                      isOn: !_skippedTyped.contains(bill),
                      onChanged: (isOn) => setState(
                        () => isOn
                            ? _skippedTyped.remove(bill)
                            : _skippedTyped.add(bill),
                      ),
                      onEdit: () => _edit(
                        bill.name,
                        bill.planned,
                        format,
                        (amount) => bill.planned = amount,
                      ),
                    ),
                ],
              ),
            if (alsoPaid.isNotEmpty)
              _section(
                header: SectionHeader(title: texts.alsoPaid),
                rows: [
                  for (final expense in alsoPaid.values)
                    BillRow(
                      key: ValueKey(expense.key),
                      name: expense.label,
                      details: texts.alsoPaidHint,
                      icon: _iconOf(data, expense.label, expense.categoryId),
                      tint: _tintOf(data, expense.categoryId),
                      amount: format(expense.amount),
                      isOn: _alsoPaid.containsKey(expense.key),
                      isOffer: true,
                      onChanged: (isOn) => setState(
                        () => isOn
                            ? _alsoPaid[expense.key] = expense
                            : _alsoPaid.remove(expense.key),
                      ),
                    ),
                ],
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 2, 12, 0),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                children: [
                  LinkButton(
                    texts.addBill,
                    icon: AppIcon.plus,
                    onPressed: () => context.push(
                      data.needsSetup
                          ? '/bills/new?later&$_month'
                          : '/bills/new?$_month',
                    ),
                  ),
                  if (hasOffers)
                    LinkButton(
                      texts.suggestionsStopAll,
                      isQuiet: true,
                      onPressed: _stopSuggestions,
                    ),
                ],
              ),
            ),
            if (suggested.isNotEmpty)
              _section(
                header: SectionHeader(title: texts.goalsTitle),
                rows: [
                  BillRow(
                    name: texts.setAsideAmount(
                      format(suggested.values.fold(0, (a, b) => a + b)),
                    ),
                    details: [
                      for (final view in goals)
                        if (suggested[view.goal.id] case final amount?)
                          texts.goalWithAmount(view.goal.name, format(amount)),
                    ].join('\n'),
                    icon: AppIcon.flag,
                    tint: MoneyTint.saving,
                    isOn: _setAside,
                    isOffer: true,
                    onChanged: (isOn) => setState(() => _setAside = isOn),
                  ),
                ],
              ),
            if (ended.isNotEmpty)
              _EndedNote(
                texts.endedNote(ended, format(plan.freed)),
                freed: format(plan.freed),
              ),
            if (endedOthers.isNotEmpty)
              _EndedNote(texts.endedOthers(endedOthers)),
          ],
        ),
      ],
    );
  }

  /// A title, and its rows on one card. Without rows the title says it all.
  Widget _section({
    required SectionHeader header,
    required List<Widget> rows,
  }) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: rows.isEmpty
        ? header
        : Section(
            header: header,
            child: GroupedList(
              lineStart: BillRow.lineStart(context),
              lineEnd: BillRow.lineEnd,
              children: rows,
            ),
          ),
  );

  Widget _copyRow(
    MonthData data,
    CopyRow row,
    MoneyFormat format, {
    required Offer? offer,
  }) {
    final id = row.source.seriesId;
    final isOn = !_skipped.contains(id);
    return BillRow(
      key: ValueKey(id),
      name: row.source.name,
      details: _when(row.dueDates, row.source.rhythm, _amountOf(row), format),
      icon: _iconOf(data, row.source.name, row.source.categoryId),
      tint: _tintOf(data, row.source.categoryId),
      amount: format(_amountOf(row)),
      isOn: isOn,
      onChanged: (isOn) =>
          setState(() => isOn ? _skipped.remove(id) : _skipped.add(id)),
      onEdit: () => _edit(row.source.name, _amountOf(row), format, (amount) {
        _amounts[id] = amount;
        _better.remove(id);
      }),
      offer: isOn ? offer : null,
    );
  }

  /// A bill that is in the month already. All payments of a weekly one stand in
  /// one row.
  Widget _savedRow(MonthData data, MonthBill bill, MoneyFormat format) {
    final item = bill.next ?? bill.payments.last;
    final isSkipped = bill.counted.isEmpty;
    return ListRow(
      key: ValueKey(bill.first.id),
      leading: IconTile(
        _iconOf(data, item.name, item.categoryId),
        tint: _tintOf(data, item.categoryId),
      ),
      title: item.name,
      details: isSkipped
          ? Texts.of(context).skipped
          : bill.isSeveral
          ? Texts.of(context).billPaidOf(bill.paid, bill.counted.length)
          : item.dueDate == null
          ? null
          : shortDate(context, item.dueDate!),
      amount: format(
        isSkipped || !bill.isSeveral ? item.actual ?? item.planned : bill.total,
      ),
      isQuiet: isSkipped,
      onTap: () => context.push('/bills/item/${item.id}'),
    );
  }

  /// When a bill is due, how often if not every month, and what several payments
  /// make together.
  String _when(
    List<Day?> dates,
    BillRhythm? rhythm,
    int planned,
    MoneyFormat format,
  ) {
    final texts = Texts.of(context);
    if (rhythm == null || rhythm.isOrdinary) return _dates(dates);
    if (dates.isEmpty) {
      final next = rhythm.nextFrom(_period.end);
      return [
        rhythm.nameIn(texts),
        if (next != null) texts.billNext(fullDate(context, next)),
      ].join(', ');
    }
    return dates.length == 1
        ? '${rhythm.nameIn(texts)}, ${_dates(dates)}'
        : texts.billCopies(dates.length, format(planned * dates.length));
  }

  String _dates(List<Day?> dates) => [
    for (final date in dates)
      if (date != null) shortDate(context, date),
  ].join(', ');

  AppIcon _iconOf(MonthData data, String name, String categoryId) {
    final category = data.categories[categoryId];
    return billIcon(name, icon: category?.icon, builtIn: category?.builtIn);
  }

  MoneyTint _tintOf(MonthData data, String categoryId) {
    final category = data.categories[categoryId];
    return categoryTint(bucket: category?.bucket, builtIn: category?.builtIn);
  }
}

/// Chooses the month to copy from.
class _SourceMenu extends StatelessWidget {
  const _SourceMenu({
    required this.sources,
    required this.chosen,
    required this.onChosen,
    required this.child,
  });

  final List<Period> sources;
  final Period chosen;
  final ValueChanged<Period> onChosen;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopupMenuButton<Period>(
    tooltip: Texts.of(context).copyFrom,
    position: PopupMenuPosition.under,
    clipBehavior: Clip.antiAlias,
    borderRadius: BorderRadius.circular(Radii.field),
    onSelected: (period) {
      if (period != chosen) onChosen(period);
    },
    itemBuilder: (context) => [
      for (final source in sources)
        PopupMenuItem(
          value: source,
          child: Semantics(
            selected: source == chosen,
            child: Row(
              spacing: 12,
              children: [
                Expanded(child: Text(monthName(context, source))),
                if (source == chosen) const LineIcon(AppIcon.check, size: 20),
              ],
            ),
          ),
        ),
    ],
    child: child,
  );
}

/// "From April", at the end of the title row.
class _FromMonth extends StatelessWidget {
  const _FromMonth(this.from, {required this.canChange});

  final Period from;
  final bool canChange;

  /// Whether it fits into the title row without breaking the title. With large
  /// text or on a small phone it often does not.
  static bool fitsBeside(
    BuildContext context, {
    required String title,
    required Period from,
  }) {
    final styles = TextStyles.of(context);
    // The back button, the arrow, and the space around them.
    const others = 112;
    final texts = Texts.of(context);
    final words = texts.copyFromMonth(shortMonthName(context, from));
    return widthOfText(
              context,
              title,
              styles.pageTitle,
              // As much as the title grows at most.
              scaler: MediaQuery.textScalerOf(context)
                  .clamp(maxScaleFactor: 1.5),
            ) +
            widthOfText(context, words, styles.linkText) +
            others <=
        MediaQuery.widthOf(context);
  }

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 3,
          children: [
            Text(
              Texts.of(context).copyFromMonth(shortMonthName(context, from)),
              style: canChange ? styles.linkText : styles.bodySoft,
            ),
            if (canChange) LineIcon(AppIcon.down, size: 18, color: styles.link),
          ],
        ),
      ),
    );
  }
}

/// Good news: what has been paid off, and what that frees.
class _EndedNote extends StatelessWidget {
  const _EndedNote(this.text, {this.freed});

  final String text;

  /// The amount in [text].
  final String? freed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(22, 10, 22, 0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        const IconTile(AppIcon.check, tint: MoneyTint.saving),
        Expanded(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 38),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              heightFactor: 1,
              child: MoneyText(
                text,
                strong: [?freed],
                style: TextStyles.of(context).bodySoft,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
