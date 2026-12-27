import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/ledger_store.dart';
import '../../domain/calendar.dart';
import '../../domain/copy_plan.dart';
import '../../domain/models.dart';
import '../../domain/month_rules.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/beam.dart';
import '../../ui/dates.dart';
import '../../ui/goal_field.dart';
import '../../ui/money_format.dart';
import '../../ui/palette.dart';
import '../../ui/sheet.dart';

final _sourcesProvider = FutureProvider.autoDispose
    .family<List<CopySource>, Period>(
      (ref, period) => ref.watch(ledgerStoreProvider).copySources(period),
    );

/// Plans a month in one go: pick what to copy, see what is left, confirm.
/// Nothing is saved before the button at the bottom.
class NewMonthScreen extends ConsumerStatefulWidget {
  const NewMonthScreen({super.key});

  @override
  ConsumerState<NewMonthScreen> createState() => _NewMonthScreenState();
}

class _NewMonthScreenState extends ConsumerState<NewMonthScreen> {
  // The month this was opened for, also if midnight passes meanwhile.
  late final _period = ref.read(shownPeriodProvider);
  Period? _from;
  var _saving = false;

  /// Unticked series, and amounts that differ from the month copied from.
  final _skipped = <String>{};
  final _amounts = <String, int>{};

  /// `carry`, `fresh` or the ID of a goal. Null until chosen. Leaving it open
  /// is allowed: nothing is carried then.
  String? _carry;

  /// Whether this month's part for goals is set aside as well.
  var _setAside = true;

  int _amountOf(CopyRow row) =>
      _amounts[row.source.seriesId] ?? row.source.planned;

  Future<void> _start(
    MonthData data,
    List<CopyRow> chosen,
    int? leftover,
    Map<String, int> setAside,
  ) async {
    if (_saving) return;
    setState(() => _saving = true);
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(ledgerStoreProvider);
    final month = shortMonthName(context, data.period);
    try {
      final carry = _carry;
      final start = await store.startMonth(
        period: data.period,
        copy: [for (final row in chosen) (row: row, planned: _amountOf(row))],
        carry: leftover == null || carry == null
            ? null
            : (decidedOn: leftover, carryIn: carry == 'fresh' ? 0 : leftover),
        setAside: setAside,
        today: ref.read(todayProvider),
      );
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
    }
  }

  Future<void> _editAmount(CopyRow row, MoneyFormat format) async {
    final amount = await showDialog<int>(
      context: context,
      builder: (context) => _AmountDialog(
        name: row.source.name,
        amount: _amountOf(row),
        format: format,
      ),
    );
    if (amount != null && mounted) {
      setState(() => _amounts[row.source.seriesId] = amount);
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final data = ref.watch(monthDataProvider(_period)).value;
    final calendar = ref.watch(calendarProvider).value;
    final format = ref.watch(moneyFormatProvider);
    final today = ref.watch(todayProvider);
    final title = Text(
      data == null
          ? ''
          : texts.newMonthTitle(shortMonthName(context, data.period)),
    );
    if (data == null || calendar == null || data.copySources.isEmpty) {
      return Scaffold(appBar: AppBar(title: title));
    }

    final from = _from ?? data.copySources.first;
    final sources = ref.watch(_sourcesProvider(from)).value;
    if (sources == null) return Scaffold(appBar: AppBar(title: title));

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
    // Once the month is set up, the Month screen asks this instead.
    final leftover = data.isSetUp ? null : data.undecidedCarry(today);
    final goals = ref.watch(goalsProvider(data.period)).value;
    if (goals == null) return Scaffold(appBar: AppBar(title: title));
    MonthSummary summaryWith(int setAside) => data.summary(
      today,
      setAside: setAside,
      carryIn: leftover == null || _carry == null
          ? null
          : (_carry == 'fresh' ? 0 : leftover),
      adding: [
        for (final row in chosen)
          for (final _ in row.dueDates)
            FixedItem(
              id: row.source.seriesId,
              name: row.source.name,
              planned: _amountOf(row),
            ),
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
    // Only for the month in progress. Before that the money is not there yet,
    // and once it is set up the Month screen offers it.

    final suggested = {
      if (!data.isSetUp && data.period.contains(today))
        for (final share in planGoals(
          plannedGoals(goals, extra: extra),
          data,
          calendar,
          summaryWith(extra.values.fold(0, (a, b) => a + b)),
          exponent: format.exponent,
        ).shares)
          if (share.suggested > 0) share.id: share.suggested,
    };
    // Setting more aside than is left would only make the month go over.
    if (suggested.values.fold(0, (a, b) => a + b) >
        summaryWith(extra.values.fold(0, (a, b) => a + b)).left) {
      suggested.clear();
    }
    final setAside = {
      for (final id in {...extra.keys, if (_setAside) ...suggested.keys})
        id: (extra[id] ?? 0) + (_setAside ? suggested[id] ?? 0 : 0),
    };
    final summary = summaryWith(setAside.values.fold(0, (a, b) => a + b));
    final month = shortMonthName(context, data.period);
    final ended = [
      for (final row in plan.rows)
        if (row.state == CopyState.ended) row.source.name,
    ];

    return Scaffold(
      appBar: AppBar(title: title),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          if (summary.hasSalary)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    summary.isOver
                        ? texts.shortAfterSetup
                        : texts.leftAfterSetup,
                    style: styles.bodyMedium,
                  ),
                  Text(
                    format(summary.left.abs()),
                    style: styles.headlineSmall!.copyWith(
                      fontSize: 32,
                      color: summary.isOver ? Palette.of(context).over : null,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Beam(summary: summary, format: format),
                ],
              ),
            )
          else
            ListTile(
              onTap: () => context.push('/salary'),
              title: Text(texts.addSalaryHint, style: styles.bodyLarge),
              trailing: const Icon(Icons.chevron_right),
            ),
          const Divider(),
          if (leftover != null) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Text(
                leftover > 0
                    ? texts.endedLeft(
                        shortMonthName(context, data.previous!.period),
                        format(leftover),
                      )
                    : texts.endedOver(
                        shortMonthName(context, data.previous!.period),
                        format(-leftover),
                      ),
                style: styles.titleMedium,
              ),
            ),
            RadioGroup<String>(
              groupValue: _carry,
              onChanged: (value) => setState(() => _carry = value),
              child: Column(
                children: [
                  RadioListTile(
                    value: 'carry',

                    title: Text(
                      leftover > 0
                          ? texts.carryLeft(month)
                          : texts.carryOver(month),
                      style: styles.bodyLarge,
                    ),
                  ),
                  for (final goal in toGoal)
                    RadioListTile(
                      value: goal.id,
                      title: Text(
                        texts.leftToGoal(goal.name),
                        style: styles.bodyLarge,
                      ),
                    ),
                  RadioListTile(
                    value: 'fresh',
                    title: Text(texts.carryFresh, style: styles.bodyLarge),
                  ),
                ],
              ),
            ),
            const Divider(),
          ],
          if (suggested.isNotEmpty) ...[
            CheckboxListTile(
              value: _setAside,
              onChanged: (value) => setState(() => _setAside = value!),
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                texts.setAsideAmount(
                  format(suggested.values.fold(0, (a, b) => a + b)),
                ),
                style: styles.bodyLarge,
              ),
              subtitle: Text(
                [
                  for (final view in goals)
                    if (suggested[view.goal.id] case final amount?)
                      texts.goalWithAmount(view.goal.name, format(amount)),
                ].join('\n'),
                style: styles.labelMedium,
              ),
            ),
            const Divider(),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: DropdownButtonFormField<Period>(
              initialValue: from,
              isExpanded: true,
              style: Theme.of(context).textTheme.bodyLarge,
              decoration: InputDecoration(labelText: texts.copyFrom),
              items: [
                for (final source in data.copySources)
                  DropdownMenuItem(
                    value: source,
                    child: Text(monthName(context, source)),
                  ),
              ],
              onChanged: (period) => setState(() {
                if (period == from) return;
                _from = period;
                _skipped.clear();
                _amounts.clear();
              }),
            ),
          ),
          if (ready.length > 1)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: TextButton(
                  onPressed: () => setState(() {
                    if (chosen.length == ready.length) {
                      _skipped.addAll(ready.map((r) => r.source.seriesId));
                    } else {
                      _skipped.clear();
                    }
                  }),
                  child: Text(
                    chosen.length == ready.length
                        ? texts.selectNone
                        : texts.selectAll,
                  ),
                ),
              ),
            ),
          for (final row in plan.rows)
            if (row.state != CopyState.ended)
              _CopyTile(
                row: row,
                amount: _amountOf(row),
                format: format,
                isChosen: !_skipped.contains(row.source.seriesId),
                onChosen: (chosen) => setState(
                  () => chosen
                      ? _skipped.remove(row.source.seriesId)
                      : _skipped.add(row.source.seriesId),
                ),
                onEdit: () => _editAmount(row, format),
                onUseActual: () => setState(
                  () => _amounts[row.source.seriesId] = row.differentActual!,
                ),
              ),
          if (ended.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Text(
                texts.endedNote(ended.join(', '), format(plan.freed)),
                style: styles.bodyMedium,
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton(
          onPressed: _saving || (data.isSetUp && chosen.isEmpty)
              ? null
              : () => _start(data, chosen, leftover, setAside),
          child: Text(
            data.isSetUp || data.fixed.isNotEmpty
                ? texts.addCount(chosen.length)
                : texts.startMonth(month),
          ),
        ),
      ),
    );
  }
}

class _CopyTile extends StatelessWidget {
  const _CopyTile({
    required this.row,
    required this.amount,
    required this.format,
    required this.isChosen,
    required this.onChosen,
    required this.onEdit,
    required this.onUseActual,
  });

  final CopyRow row;
  final int amount;
  final MoneyFormat format;
  final bool isChosen;
  final ValueChanged<bool> onChosen;
  final VoidCallback onEdit;
  final VoidCallback onUseActual;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final isReady = row.state == CopyState.ready;
    final actual = row.differentActual;
    final details = !isReady
        ? texts.alreadyAdded
        : [
            for (final date in row.dueDates)
              if (date != null) texts.dueOn(shortDate(context, date)),
          ].join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: CheckboxListTile(
                value: isReady ? isChosen : true,
                onChanged: isReady ? (value) => onChosen(value!) : null,
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: const EdgeInsets.only(left: 4),
                title: Text(row.source.name, style: styles.bodyLarge),
                subtitle: details.isEmpty
                    ? null
                    : Text(details, style: styles.labelMedium),
              ),
            ),
            if (isReady)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: MergeSemantics(
                  child: Semantics(
                    label: texts.editAmountOf(row.source.name),
                    child: TextButton(
                      onPressed: onEdit,
                      child: Text(
                        format(amount),
                        style: const TextStyle(
                          fontFeatures: [FontFeature.tabularFigures()],
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (isReady && isChosen && actual != null && amount != actual)
          Padding(
            padding: const EdgeInsets.only(left: 64, bottom: 4),
            child: ActionChip(
              label: Text(texts.useActual(format(actual))),
              onPressed: onUseActual,
            ),
          ),
      ],
    );
  }
}

class _AmountDialog extends StatefulWidget {
  const _AmountDialog({
    required this.name,
    required this.amount,
    required this.format,
  });

  final String name;
  final int amount;
  final MoneyFormat format;

  @override
  State<_AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends State<_AmountDialog> {
  final _form = GlobalKey<FormState>();
  late final _text = TextEditingController(
    text: widget.format.editable(widget.amount),
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(widget.name),
      content: Form(
        key: _form,
        child: AmountField(
          controller: _text,
          format: widget.format,
          label: '${texts.amount} (${widget.format.currency})',
          autofocus: true,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(texts.cancel),
        ),
        TextButton(
          onPressed: () {
            if (!_form.currentState!.validate()) return;
            Navigator.pop(context, widget.format.parse(_text.text));
          },
          child: Text(texts.save),
        ),
      ],
    );
  }
}
