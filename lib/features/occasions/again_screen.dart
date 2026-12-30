import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/occasion_store.dart';
import '../../domain/festivals.dart';
import '../../domain/models.dart';
import '../../domain/occasions.dart';
import '../../l10n/app_localizations.dart';
import '../../state/festivals.dart';
import '../../state/occasions.dart';
import '../../state/providers.dart';
import '../../ui/amount_dialog.dart';
import '../../ui/balanced_text.dart';
import '../../ui/big_amount.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/festival_look.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/list_row.dart';
import '../../ui/money_text.dart';
import '../../ui/occasion_look.dart';
import '../../ui/pill.dart';
import '../../ui/section_header.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';
import 'occasion_texts.dart';

/// What was really paid the last time, line by line, to plan it again with one
/// tap. Every amount can be left out or changed first, and none is made up.
class AgainScreen extends ConsumerStatefulWidget {
  const AgainScreen.next({
    required String this.likeId,
    this.festivalNumber,
    super.key,
  }) : occasionId = null;

  /// For one that is there already and has no amounts yet.
  const AgainScreen.into({required String this.occasionId, super.key})
    : likeId = null,
      festivalNumber = null;

  /// The last time, of which a new one is made.
  final String? likeId;

  /// Which time of the festival, see [FestivalForms].
  final String? festivalNumber;
  final String? occasionId;

  @override
  ConsumerState<AgainScreen> createState() => _AgainScreenState();
}

class _Line {
  _Line({required this.name, required this.categoryId, required this.paid})
    : amount = paid;

  final String name;
  final String? categoryId;

  /// The last time.
  final int paid;
  int amount;
  var isWanted = true;
}

class _AgainScreenState extends ConsumerState<AgainScreen> {
  OccasionView? _last;

  /// The one that gets the amounts, or null for a new one.
  OccasionView? _into;
  NextTime? _next;
  var _lines = const <_Line>[];

  /// Null as long as it follows the lines.
  int? _budget;
  var _isBusy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final actions = ref.read(festivalActionsProvider);
    final store = ref.read(occasionStoreProvider);
    final form = ref.read(festivalFormsProvider)[widget.festivalNumber];
    final view = await store.one(widget.occasionId ?? widget.likeId!);
    if (!mounted) return;
    final isNew = widget.occasionId == null;
    final last = view == null || isNew ? view : await actions.lastTime(view);
    final next = view != null && isNew
        ? await actions.nextLike(view, date: form?.date)
        : null;
    if (!mounted) return;
    if (last == null) return closeSheet(context);
    final texts = Texts.of(context);
    setState(() {
      _last = last;
      _next = next;
      _into = isNew ? null : view;
      _lines = [
        for (final cost in last.costs)
          _Line(
            name: cost.name,
            categoryId: cost.row.categoryId,
            paid: cost.sum.spent,
          ),
        // So that it adds up to what was spent.
        if (last.sum.other > 0)
          _Line(
            name: texts.occasionElsewhere,
            categoryId: null,
            paid: last.sum.other,
          ),
      ];
    });
  }

  int get _sum =>
      _lines.fold(0, (sum, line) => line.isWanted ? sum + line.amount : sum);

  int get _planned => _budget ?? _sum;

  Future<void> _change(_Line line) async {
    final amount = await askAmount(
      context,
      title: line.name,
      amount: line.amount,
      format: ref.read(moneyFormatProvider),
    );
    if (amount == null || !mounted) return;
    setState(() {
      line
        ..amount = amount
        ..isWanted = true;
    });
  }

  Future<void> _changeBudget() async {
    final amount = await askAmount(
      context,
      title: Texts.of(context).occasionBudget,
      amount: _planned,
      format: ref.read(moneyFormatProvider),
    );
    if (amount == null || !mounted) return;
    // Emptied, it follows the lines again.
    setState(() => _budget = amount == 0 ? null : amount);
  }

  Future<void> _save({required bool isEmpty}) async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final actions = ref.read(festivalActionsProvider);
    final store = ref.read(occasionStoreProvider);
    final lines = <AgainLine>[
      if (!isEmpty)
        for (final line in _lines)
          if (line.isWanted)
            (
              name: line.name,
              categoryId: line.categoryId,
              planned: line.amount,
            ),
    ];
    final budget = isEmpty || _planned == 0 ? null : _planned;
    try {
      if (budget != null) {
        await ref
            .read(settingsStoreProvider)
            .setCurrency(ref.read(moneyFormatProvider).currency);
      }
      if (_into case final into?) {
        final undo = await actions.planInto(into, lines, budget: budget);
        showUndo(messenger, texts, texts.againDone(into.name), undo);
        if (mounted) closeSheet(context);
        return;
      }
      final next = _next!;
      final id = await actions.add(
        next.festival,
        () => store.add(
          name: next.name,
          kind: _last!.row.kind,
          start: next.start,
          end: next.end,
          budget: budget,
          costs: lines,
        ),
      );
      // Not in place of another page, when someone went back meanwhile.
      if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
        router.pushReplacement('/occasions/item/$id').ignore();
      }
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(texts.saveFailed)));
      if (mounted) setState(() => _isBusy = false);
    }
  }

  void _edit() => context.pushReplacement(
    '/occasions/new?like=${widget.likeId}'
    '${widget.festivalNumber == null ? '' : '&festival=${widget.festivalNumber}'}',
  );

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final last = _last;
    if (last == null) return HeroPage(title: '', slivers: const []);
    final format = ref.watch(moneyFormatProvider);
    final styles = TextStyles.of(context);
    final next = _next;
    final planned = _planned;
    final note = switch (next) {
      (:final festival?, :final date?, name: _, start: _, end: _) =>
        date.certainty == DateCertainty.official
            ? null
            : dayNote(context, festival, date),
      // Only the old day, a year later.
      (date: null, festival: _, name: _, start: _, end: _)
          when last.row.kind == OccasionKind.festival =>
        texts.occasionDateMoves,
      _ => null,
    };

    return HeroPage(
      title: _into?.name ?? next!.name,
      actions: [
        if (_into == null)
          IconButton(
            onPressed: _isBusy ? null : _edit,
            icon: const LineIcon(AppIcon.pencil),
            tooltip: texts.againEdit,
          ),
      ],
      hero: _Hero(last: last, next: next, into: _into),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          MainButton(
            planned > 0 ? texts.againWith(format(planned)) : texts.againPlain,
            height: 56,
            onPressed: _isBusy || !_lines.any((line) => line.isWanted)
                ? null
                : () => _save(isEmpty: false),
          ),
          // Two large ones would cover half of a small phone. A form that is
          // filled in by hand is behind the pencil.
          if (_into == null && !hasLargeText(context))
            MainButton(
              texts.againEmpty,
              kind: MainButtonKind.outline,
              onPressed: _isBusy ? null : () => _save(isEmpty: true),
            ),
        ],
      ),
      slivers: [
        if (note != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
              child: Balanced(child: Text(note, style: styles.rowDetail)),
            ),
          ),
        SliverToBoxAdapter(
          child: Section(
            header: SectionHeader(title: texts.againTitle),
            child: GroupedList(
              lineStart: 65,
              children: [
                for (final line in _lines)
                  ListRow(
                    padding: const EdgeInsetsDirectional.only(start: 5, end: 9),
                    leading: CheckCircle(
                      isOn: line.isWanted,
                      label: line.name,
                      onChanged: (isWanted) =>
                          setState(() => line.isWanted = isWanted),
                    ),
                    title: line.name,
                    details: line.paid > 0
                        ? texts.occasionCostLast(format(line.paid))
                        : texts.againNothing,
                    amount: line.amount > 0 ? format(line.amount) : null,
                    isQuiet: !line.isWanted,
                    trailing: const LineIcon(AppIcon.pencil, size: 18),
                    onTap: () => _change(line),
                  ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: GroupedList(
              children: [
                ListRow(
                  padding: const EdgeInsetsDirectional.only(start: 17, end: 9),
                  title: texts.occasionBudget,
                  amount: planned > 0 ? format(planned) : null,
                  details: planned > 0 ? null : texts.occasionCostNoAmount,
                  trailing: const LineIcon(AppIcon.pencil, size: 18),
                  onTap: _changeBudget,
                ),
              ],
            ),
          ),
        ),
        if (_into == null && hasLargeText(context))
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: MainButton(
                texts.againEmpty,
                kind: MainButtonKind.outline,
                onPressed: _isBusy ? null : () => _save(isEmpty: true),
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 16, 28, 0),
            child: Balanced(
              child: Text(
                texts.occasionOnlyGroups,
                textAlign: TextAlign.center,
                style: styles.rowDetail,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// What the last time came to, and how that was beside the plan.
class _Hero extends ConsumerWidget {
  const _Hero({required this.last, required this.next, required this.into});

  final OccasionView last;
  final NextTime? next;
  final OccasionView? into;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final format = ref.watch(moneyFormatProvider);
    final today = ref.watch(todayProvider);
    final start = into?.row.startDay ?? next!.start;
    final end = into?.row.endDay ?? next?.end;
    final festival =
        next?.festival ??
        ref.watch(festivalMatchesProvider)?[last.id]?.festival;
    final before = last.sum.budget ?? last.sum.planned;
    final more = last.sum.spent - before;
    final time = occasionTime(start: start, end: end, today: today);
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 2, 22, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(occasionDates(context, start, end), style: styles.label),
              Pill(
                occasionWhen(
                  texts,
                  time,
                  length: end == null ? 1 : end.daysSince(start) + 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(texts.occasionLastSpent, style: styles.label),
                      BigAmount(last.sum.spent, format: format),
                      if (before > 0)
                        MoneyText(
                          more > 0
                              ? texts.occasionCostOver(format(more))
                              : more < 0
                              ? texts.occasionCostUnder(format(-more))
                              : texts.occasionCostExact,
                          style: styles.body,
                        ),
                    ],
                  ),
                ),
              ),
              // Large words need all of the room.
              if (festival != null && !hasLargeText(context))
                FestivalPicture(festival, size: 64),
            ],
          ),
        ],
      ),
    );
  }
}
