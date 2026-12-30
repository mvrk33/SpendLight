import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/occasion_store.dart';
import '../../domain/calendar.dart';
import '../../domain/event_link.dart';
import '../../domain/festivals.dart';
import '../../domain/models.dart';
import '../../domain/occasions.dart';
import '../../l10n/app_localizations.dart';
import '../../state/event_counter.dart';
import '../../state/festivals.dart';
import '../../state/goals.dart';
import '../../state/language.dart';
import '../../state/occasions.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/balanced_text.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/chip_label.dart';
import '../../ui/day_field.dart';
import '../../ui/festival_look.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/list_row.dart';
import '../../ui/occasion_look.dart';
import '../../ui/palette.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';
import 'occasion_texts.dart';
import '../../ui/field_label.dart';

/// Makes an occasion, or changes one. What it costs is added on its own page,
/// apart from a first list of names.
class OccasionSheet extends ConsumerStatefulWidget {
  const OccasionSheet({
    this.occasionId,
    this.likeId,
    this.askedNumber,
    this.festivalNumber,
    super.key,
  });

  final String? occasionId;

  /// The one that a new one begins as a copy of, such as that of last year.
  final String? likeId;

  /// What a new one is filled in with, see [AskedForms].
  final String? askedNumber;

  /// Which time of which festival it is for, see [FestivalForms].
  final String? festivalNumber;

  @override
  ConsumerState<OccasionSheet> createState() => _OccasionSheetState();
}

class _OccasionSheetState extends ConsumerState<OccasionSheet> with SavesOnce {
  static const _longestName = 40;

  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _budget = TextEditingController();
  late final Day _today = ref.read(todayProvider);
  late final Day _first = Day(_today.year - 10, 1, 1);

  /// Ten years ahead, or as far as the festival is that was chosen.
  Day get _last =>
      Day(math.max(_today.year + 10, _date?.start.year ?? 0), 12, 31);

  /// Null until it is chosen. Nobody plans a wedding for today.
  Day? _start;
  Day? _end;
  OccasionView? _view;
  OccasionView? _like;
  OccasionWish? _asked;
  Starter? _starter;

  /// The festival it is, and when the list has it next.
  Festival? _festival;
  FestivalDate? _date;

  /// Costs of [_starter] that are not wanted.
  final _leftOut = <StarterCost>{};
  var _isBudgetLeftOut = false;
  var _isReady = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final id = widget.occasionId ?? widget.likeId;
    if (id != null) {
      final view = await ref.read(occasionStoreProvider).one(id);
      if (!mounted) return;
      if (view == null) return closeSheet(context);
      final row = view.row;
      final format = ref.read(moneyFormatProvider);
      // Nobody typed it for the next one, so it stays as hidden as on the page
      // behind.
      _isBudgetLeftOut =
          widget.occasionId == null && format.isHidden && row.budget != null;
      if (row.budget case final budget? when !_isBudgetLeftOut) {
        _budget.text = format.plain(budget);
      }
      if (widget.occasionId != null) {
        _view = view;
        _name.text = row.name;
        _start = row.startDay;
        _end = row.endDay ?? row.startDay;
      } else {
        _like = view;
        final next = await ref
            .read(festivalActionsProvider)
            .nextLike(view, date: _asFestival?.date);
        if (!mounted) return;
        _festival = next.festival;
        _date = next.date;
        _name.text = next.name;
        _start = next.start;
        _end = next.end ?? next.start;
      }
    } else if (_asFestival case (:final festival, :final date)) {
      _festival = festival;
      _date = date;
      final name = festivalName(ref.read(textsProvider), festival.key) ?? '';
      _name.text = '$name ${date.start.year}';
      _start = date.start;
      // Of a month or a year only its first day would be too long.
      _end = date.hasDay ? date.end : date.start;
    } else if (ref.read(askedFormsProvider)[widget.askedNumber]
        case final OccasionWish asked) {
      _asked = asked;
      _name.text = asked.name.characters.take(_longestName).string;
      if (asked.day case final day? when day >= _first && day <= _last) {
        _start = _end = day;
      }
      _starter = starterFor(asked.kind, asked.name, [
        ref.read(textsProvider),
        // The event may have been named before the language was chosen.
        lookupTexts(const Locale('en')),
      ]);
    }
    setState(() => _isReady = true);
  }

  ({Festival festival, FestivalDate date})? get _asFestival =>
      ref.read(festivalFormsProvider)[widget.festivalNumber];

  /// What it could need, to begin with.
  List<StarterCost> get _costs => _like != null
      ? const []
      : _starter?.costs ??
            switch (_festival) {
              final festival? => costsFor(festival),
              null => const [],
            };

  @override
  void dispose() {
    _name.dispose();
    _budget.dispose();
    super.dispose();
  }

  void _choose(Starter starter) {
    final texts = Texts.of(context);
    final before = _starter;
    final name = _name.text.trim();
    setState(() {
      // A name that was typed stays.
      if (name.isEmpty ||
          before != null && name == starterName(texts, before)) {
        _name.text = starter == Starter.other
            ? ''
            : starterName(texts, starter);
      }
      _starter = starter;
      _leftOut.clear();
    });
  }

  void _want(StarterCost cost, bool isWanted) =>
      setState(() => isWanted ? _leftOut.remove(cost) : _leftOut.add(cost));

  /// The one that was made, to be opened next.
  String? _added;

  Future<void> _save() async {
    final texts = Texts.of(context);
    final format = ref.read(moneyFormatProvider);
    final store = ref.read(occasionStoreProvider);
    final name = _name.text.trim();
    final start = _start!;
    final budget = _budget.text.trim().isEmpty
        ? null
        : format.parse(_budget.text);
    if (budget != null) {
      await ref.read(settingsStoreProvider).setCurrency(format.currency);
    }
    if (_view case final view?) {
      return store.update(
        view.id,
        name: name,
        kind: view.row.kind,
        start: start,
        end: _end,
        budget: budget,
      );
    }
    Future<String> add() => store.add(
      name: name,
      kind:
          _like?.row.kind ??
          _starter?.kind ??
          _asked?.kind ??
          (_festival == null ? OccasionKind.other : OccasionKind.festival),
      start: start,
      end: _end,
      budget: budget,
      like: _like?.id,
      costs: [
        for (final cost in _costs)
          if (!_leftOut.contains(cost))
            (
              name: starterCostName(texts, cost),
              categoryId: cost.categoryId,
              planned: 0,
            ),
      ],
    );
    _added = switch (_asked?.eventId) {
      final eventId? =>
        await ref.read(settingsStoreProvider).linkEvent(eventId, add),
      null => await ref.read(festivalActionsProvider).add(_festival, add),
    };
  }

  Future<void> _press() async {
    if (!isComplete(_form)) return;
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final texts = Texts.of(context);
    final name = _name.text.trim();
    final calendar = ref.read(calendarProvider).value;
    // What comes once in twelve years is planned to save up for it.
    final isForSaving =
        calendar != null &&
        _view == null &&
        (_festival?.isRare ?? false) &&
        isWorthSavingEarly(
          calendar,
          ref.read(currentPeriodProvider),
          _start!,
          isRare: true,
        );
    await saveOnce(_save);
    if (_added case final id?) {
      router.push('/occasions/item/$id').ignore();
      if (isForSaving) router.push('/occasions/item/$id/save').ignore();
      if (_asked != null) showPlanned(messenger, texts, name);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isReady) return const SizedBox(height: 200);
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final palette = Palette.of(context);
    final format = ref.watch(moneyFormatProvider);
    final runSpacing = hasLargeText(context) ? 8.0 : 0.0;
    final costs = _costs;
    final isNew = _view == null && _like == null && _festival == null;

    Widget title(String text) => Padding(
      padding: const EdgeInsets.only(top: 4, left: 2, right: 2),
      child: Semantics(header: true, child: Text(text, style: styles.section)),
    );
    Widget note(String text) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Balanced(child: Text(text, style: styles.rowDetail)),
    );

    return Form(
      key: _form,
      child: SheetBody(
        title: _view == null
            ? _like == null
                  ? texts.occasionAdd
                  : texts.occasionNext
            : texts.occasionEdit,
        problem: saveError,
        button: MainButton(texts.save, onPressed: isSaving ? null : _press),
        children: [
          if (isNew) ...[
            title(texts.occasionWhat),
            Wrap(
              spacing: 8,
              runSpacing: runSpacing,
              children: [
                for (final starter in Starter.values)
                  ChoiceChip(
                    avatar: LineIcon(
                      occasionIcon(starter.kind),
                      size: 20,
                      color: starter == _starter
                          ? palette.onChosen
                          : palette.link,
                    ),
                    label: ChipLabel(starterName(texts, starter)),
                    selected: starter == _starter,
                    showCheckmark: false,
                    onSelected: (_) => _choose(starter),
                  ),
              ],
            ),
          ],
          TextFormField(
            controller: _name,
            maxLength: _longestName,
            // Keyboards learn from what is typed.
            enableIMEPersonalizedLearning: false,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              label: FieldLabel(texts.name),
              counterText: '',
            ),
            autovalidateMode: AutovalidateMode.onUserInteractionIfError,
            validator: (text) =>
                (text ?? '').trim().isEmpty ? texts.nameMissing : null,
          ),
          FormField<Day>(
            validator: (_) =>
                _start == null ? texts.occasionStartMissing : null,
            builder: (field) => DayField(
              label: texts.occasionStart,
              day: _start,
              from: _today,
              first: _first,
              last: _last,
              problem: _start == null ? field.errorText : null,
              onChanged: (day) => setState(() {
                // It keeps its length.
                _end = switch ((_start, _end)) {
                  (final start?, final end?) => day.addDays(
                    end.daysSince(start),
                  ),
                  _ => day,
                };
                _start = day;
              }),
            ),
          ),
          if (_start case final start?)
            DayField(
              label: texts.occasionEnd,
              day: _end,
              first: start,
              last: Day(_last.year + 1, 12, 31),
              onChanged: (day) => setState(() => _end = day),
            ),
          if ((_festival, _date) case (final festival?, final date?))
            note(dayNote(context, festival, date))
          else if (_like?.row.kind == OccasionKind.festival)
            note(texts.occasionDateMoves),
          AmountField(
            controller: _budget,
            format: format,
            label: texts.occasionBudget,
            helper: _isBudgetLeftOut
                ? texts.occasionBudgetHidden
                : texts.notNeeded,
            isOptional: true,
            allowZero: false,
          ),
          if (costs.isNotEmpty) ...[
            title(texts.occasionCostsPick),
            note(texts.occasionCostsPickHint),
            // A chip has only one line, which large words would not fit on.
            if (hasLargeText(context))
              GroupedList(
                margin: EdgeInsets.zero,
                lineStart: 65,
                children: [
                  for (final cost in costs)
                    ListRow(
                      padding: const EdgeInsetsDirectional.only(
                        start: 5,
                        end: 17,
                      ),
                      leading: CheckCircle(
                        isOn: !_leftOut.contains(cost),
                        label: starterCostName(texts, cost),
                        onChanged: (isWanted) => _want(cost, isWanted),
                      ),
                      title: starterCostName(texts, cost),
                      onTap: () => _want(cost, _leftOut.contains(cost)),
                    ),
                ],
              )
            else
              Wrap(
                spacing: 8,
                children: [
                  for (final cost in costs)
                    FilterChip(
                      label: ChipLabel(starterCostName(texts, cost)),
                      selected: !_leftOut.contains(cost),
                      onSelected: (isWanted) => _want(cost, isWanted),
                    ),
                ],
              ),
          ],
          if (_like case final like? when like.costs.isNotEmpty)
            note(
              [
                texts.occasionCostsCopied(like.costs.length),
                if (like.costs.any((cost) => cost.sum.spent > 0))
                  texts.occasionCostsPaid,
              ].join(' '),
            ),
          note(texts.occasionOnlyGroups),
        ],
      ),
    );
  }
}
