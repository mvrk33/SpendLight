import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/occasion_store.dart';
import '../../domain/occasions.dart';
import '../../l10n/app_localizations.dart';
import '../../state/category_look_of.dart';
import '../../state/occasions.dart';
import '../../state/providers.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/category_look.dart';
import '../../ui/choice_field.dart';
import '../../ui/dates.dart';
import '../../ui/empty_state.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/list_row.dart';
import '../../ui/money_format.dart';
import '../../ui/sheet.dart';
import '../../ui/field_label.dart';

/// Picks expenses that were logged before, from any month, for an occasion.
class PickExpensesScreen extends ConsumerStatefulWidget {
  const PickExpensesScreen({required this.occasionId, super.key});

  final String occasionId;

  @override
  ConsumerState<PickExpensesScreen> createState() => _PickExpensesScreenState();
}

class _PickExpensesScreenState extends ConsumerState<PickExpensesScreen> {
  final _search = TextEditingController();
  final _chosen = <String>{};
  String? _costId;
  var _isSaving = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _toggle(String id) {
    HapticFeedback.selectionClick();
    setState(() => _chosen.contains(id) ? _chosen.remove(id) : _chosen.add(id));
  }

  Future<void> _save(OccasionView view, Set<String> ids) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(occasionStoreProvider);
    try {
      final undo = await store.place(ids, (id: view.id, costId: _costId));
      if (undo.moved > 0) {
        showUndo(
          messenger,
          texts,
          texts.occasionPicked(undo.moved, view.name),
          () => store.undoPlace(undo),
        );
      }
      if (mounted) closeSheet(context);
    } on Object {
      if (mounted) setState(() => _isSaving = false);
      messenger.showSnackBar(SnackBar(content: Text(texts.saveFailed)));
    }
  }

  /// Every word has to be in the note, the category or the amount.
  bool _fits(OccasionExpense expense, List<String> words, MoneyFormat format) {
    if (words.isEmpty) return true;
    final about = '${expense.entry.note} ${_categoryOf(expense)}'.toLowerCase();
    final rest = words.where((word) => !about.contains(word)).toList();
    if (rest.isEmpty) return true;
    // Finding a hidden amount would tell it.
    if (format.isHidden) return false;
    final amount = format.plain(expense.entry.amount);
    // Typed without the marks between thousands as well.
    final bare = amount.replaceAll(format.groupSeparator, '');
    return rest.every((word) => amount.contains(word) || bare.contains(word));
  }

  String _categoryOf(OccasionExpense expense) => categoryName(
    Texts.of(context),
    name: expense.category?.name,
    builtIn: expense.category?.builtIn,
  );

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final format = ref.watch(moneyFormatProvider);
    final all = ref.watch(occasionsProvider);
    final view = all.value?.where((o) => o.id == widget.occasionId).firstOrNull;
    final free = ref.watch(freeExpensesProvider);
    final expenses = free.value;
    if (view == null || expenses == null) {
      return HeroPage(
        title: texts.occasionPickTitle,
        slivers: [
          if (free.hasError || all.hasError)
            SliverToBoxAdapter(
              child: ReadFailed(
                onRetry: () => ref
                  ..invalidate(occasionsProvider)
                  ..invalidate(freeExpensesProvider),
              ),
            ),
        ],
      );
    }
    final words = [
      for (final word in _search.text.toLowerCase().split(' '))
        if (word.isNotEmpty) word,
    ];
    final found = [
      for (final expense in expenses)
        if (_fits(expense, words, format)) expense,
    ];
    // One that was deleted or joined another occasion meanwhile no longer counts.
    final chosen = {
      for (final expense in expenses)
        if (_chosen.contains(expense.entry.id)) expense.entry.id,
    };

    return HeroPage(
      title: texts.occasionPickTitle,
      note: texts.occasionFor(view.name),
      footer: expenses.isEmpty
          ? null
          : MainButton(
              texts.occasionPickAdd(chosen.length),
              height: 56,
              onPressed: chosen.isEmpty || _isSaving
                  ? null
                  : () => _save(view, chosen),
            ),
      slivers: [
        if (expenses.isEmpty)
          SliverToBoxAdapter(
            child: EmptyState(
              icon: AppIcon.receipt,
              title: texts.occasionExpensesNone,
              body: texts.occasionPickNone,
            ),
          )
        else ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  if (view.costs.isNotEmpty)
                    ChoiceField<String?>(
                      label: texts.occasionPickFor,
                      chosen: _costId,
                      choices: [
                        (nowhere.costId, Text(texts.occasionWhole)),
                        for (final cost in view.costs)
                          (cost.id, Text(cost.name)),
                      ],
                      onChanged: (id) => setState(() => _costId = id),
                    ),
                  TextField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    // The same words as in the notes, and just as private.
                    enableSuggestions: false,
                    autocorrect: false,
                    enableIMEPersonalizedLearning: false,
                    inputFormatters: [LengthLimitingTextInputFormatter(60)],
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      label: FieldLabel(texts.search),
                      prefixIcon: const LineIcon(AppIcon.search, size: 22),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (found.isEmpty)
            SliverToBoxAdapter(
              child: EmptyState(
                title: texts.searchNothing(_search.text.trim()),
                body: texts.occasionPickHint,
              ),
            )
          else
            SliverGroupedList(
              count: found.length,
              lineStart: 65,
              itemBuilder: (context, index) {
                final expense = found[index];
                final entry = expense.entry;
                final look = expense.category?.look;
                final category = _categoryOf(expense);
                final title = entry.note.isEmpty ? category : entry.note;
                final day = fullDate(context, entry.day);
                return ListRow(
                  key: ValueKey(entry.id),
                  padding: const EdgeInsetsDirectional.only(start: 5, end: 17),
                  leading: CheckCircle(
                    isOn: chosen.contains(entry.id),
                    label: title,
                    onChanged: (_) => _toggle(entry.id),
                  ),
                  title: title,
                  details: entry.note.isEmpty || look == null
                      ? day
                      : '$day, $category',
                  amount: format(entry.amount),
                  onTap: () => _toggle(entry.id),
                );
              },
            ),
        ],
      ],
    );
  }
}
