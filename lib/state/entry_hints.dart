import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/db/app_database.dart';
import '../domain/calendar.dart';
import '../domain/double_check.dart';
import '../domain/note_key.dart';
import '../domain/note_memory.dart';
import '../domain/spending_history.dart';
import '../domain/suggestions.dart';
import '../domain/usual_expenses.dart';
import '../domain/what_it_leaves.dart';
import 'goals.dart';
import 'providers.dart';
import 'suggestions.dart';

/// A new expense while it is being typed. A page passes on what was there 300 ms
/// after the last key.
typedef Typing = ({
  int amount,
  String note,
  Day day,

  /// Chosen already, where a button saves.
  String? categoryId,

  /// Whether a goal pays, or others share it. It is no ordinary expense then, so
  /// it is neither a bill nor something usual.
  bool hasGoal,

  /// Whether the note has the keyboard.
  bool isNoteOpen,

  /// Whether a button saves instead of a tap on a category.
  bool hasButton,
});

/// What the row above the categories shows.
sealed class EntryHint {
  const EntryHint();

  /// What the close button of the row turns off.
  SuggestionKind get kind;

  /// Stays the same as long as the row offers the same. Every pause while typing
  /// makes a new hint, also when nothing changes for the user.
  String get id;
}

/// Notes that go on from what was typed.
final class NotesHint extends EntryHint {
  const NotesHint(this.notes);

  final List<String> notes;

  @override
  SuggestionKind get kind => SuggestionKind.notes;

  @override
  String get id => 'notes ${notes.join('\n')}';
}

/// An open bill that this may be the payment of.
final class BillHint extends EntryHint {
  const BillHint(this.bill);

  final FixedItemRow bill;

  @override
  SuggestionKind get kind => SuggestionKind.bills;

  @override
  String get id => 'bill ${bill.id}';
}

final class CategoryHint extends EntryHint {
  const CategoryHint(this.remembered, this.category);

  final RememberedCategory remembered;
  final CategoryRow category;

  @override
  SuggestionKind get kind => SuggestionKind.notes;

  @override
  String get id => 'category ${remembered.key}';
}

typedef UsualChip = ({UsualExpense usual, CategoryRow category});

final class UsualHint extends EntryHint {
  const UsualHint(this.chips);

  final List<UsualChip> chips;

  @override
  SuggestionKind get kind => SuggestionKind.usual;

  @override
  String get id => 'usual ${[for (final c in chips) c.usual.key].join('\n')}';
}

/// What was known when the sheet opened, or when another day was picked. When
/// that is nothing, the row stays as it is this time.
final _historyThenProvider = Provider.autoDispose.family<SpendingHistory?, Day>(
  (ref, day) {
    // Keeps it for as long as the sheet is open.
    ref.listen(historyProvider, (_, _) {});
    return ref.read(historyProvider).value;
  },
);

/// Chosen when the sheet opens and again only for another day. Nothing else may
/// move a chip that a thumb is about to press, so the rest is only read.
final _usualProvider = Provider.autoDispose.family<List<UsualChip>, Day>((
  ref,
  day,
) {
  final history = ref.watch(_historyThenProvider(day));
  // These come a moment later when no page has used them before.
  final isReady =
      ref.watch(choicesProvider.select((choices) => choices.hasValue)) &&
      ref.watch(categoriesProvider.select((rows) => rows.hasValue));
  if (history == null || !isReady) return const [];
  final choices = ref.read(choicesProvider).requireValue;
  final categories = suggestedCategories(ref.read(categoriesProvider).value);
  final now = ref.read(clockProvider)();
  return [
    for (final usual in usualExpenses(
      history,
      today: ref.read(todayProvider),
      day: day,
      minute: now.hour * 60 + now.minute,
      offered: {...categories.keys},
      isHidden: (key) => choices.saidNo(SuggestionKind.usual, key),
    ))
      (usual: usual, category: categories[usual.categoryId]!),
  ];
});

/// The one thing to suggest while an expense is typed. Null when there is
/// nothing, and the row then says what to do next.
final entryHintProvider = Provider.autoDispose.family<EntryHint?, Typing>((
  ref,
  typing,
) {
  // Always, although it is shown last. Otherwise the chips would be chosen
  // again after something was typed and deleted.
  final usual = ref.watch(_usualProvider(typing.day));
  final history = ref.watch(historyProvider).value;
  final choices = ref.watch(choicesProvider).value;
  // From the start too, or the month would be read again for every new amount
  // while another one is on the Month screen.
  final data = ref
      .watch(monthDataProvider(ref.watch(currentPeriodProvider)))
      .value;
  if (history == null || choices == null) return null;
  final Typing(:amount, :note, :day) = typing;
  final today = ref.watch(todayProvider);
  final wantsNotes = choices.wants(SuggestionKind.notes);

  if (typing.isNoteOpen && wantsNotes) {
    final notes = completeNote(history, note, today: today);
    if (notes.isNotEmpty) return NotesHint(notes);
  }

  if (amount > 0) {
    // A bill would push aside what stands here a moment later.
    if (data == null) return null;
    final bill = openBillFor(
      data.input(),
      history,
      amount: amount,
      note: note,
      day: day,
      today: today,
      choices: choices,
      hasGoal: typing.hasGoal,
    );
    if (bill != null) {
      return BillHint(data.fixed.firstWhere((item) => item.id == bill.id));
    }
  }

  if (wantsNotes && (amount > 0 || typing.hasButton)) {
    final categories = ref.watch(suggestedCategoriesProvider);
    final remembered = categoryFor(
      history,
      note,
      offered: {...categories.keys},
      // One that was renamed may stand for something else now.
      builtIn: (key) => categories.values
          .where((c) => c.builtIn == key && c.name == null)
          .firstOrNull
          ?.id,
    );
    if (remembered != null &&
        remembered.categoryId != typing.categoryId &&
        !choices.saidNo(SuggestionKind.notes, remembered.key)) {
      return CategoryHint(remembered, categories[remembered.categoryId]!);
    }
  }

  if (amount == 0 &&
      noteKey(note).isEmpty &&
      !typing.hasGoal &&
      choices.wants(SuggestionKind.usual)) {
    final isHidden = ref.watch(moneyFormatProvider).isHidden;
    final chips = [
      for (final chip in usual)
        if (!choices.saidNo(SuggestionKind.usual, chip.usual.key) &&
            // It would fill in nothing but an amount, which is hidden.
            !(isHidden && chip.usual.label.isEmpty))
          chip,
    ];
    if (chips.isNotEmpty) return UsualHint(chips);
  }
  return null;
});

/// What a note says about its category. [isNew] when nothing is known about it.
typedef LineCategory = ({CategoryRow? category, bool isNew});

/// The category for the note of an expense that is typed in one line. It is shown
/// before anything is saved, so what was chosen once is enough.
final lineCategoryProvider = Provider.autoDispose.family<LineCategory, String>((
  ref,
  note,
) {
  final history = ref.watch(historyProvider).value;
  final choices = ref.watch(choicesProvider).value;
  final key = noteKey(note);
  if (history == null || choices == null || key.isEmpty) {
    return (category: null, isNew: false);
  }
  if (!choices.wants(SuggestionKind.notes)) {
    return (category: null, isNew: false);
  }
  final categories = ref.watch(suggestedCategoriesProvider);
  final remembered = categoryFor(
    history,
    note,
    offered: {...categories.keys},
    builtIn: (key) => categories.values
        .where((c) => c.builtIn == key && c.name == null)
        .firstOrNull
        ?.id,
    isOnceEnough: true,
  );
  final isTurnedDown =
      remembered != null &&
      choices.saidNo(SuggestionKind.notes, remembered.key);
  return (
    category: remembered == null || isTurnedDown
        ? null
        : categories[remembered.categoryId],
    isNew: remembered == null && history.withKey(key).isEmpty,
  );
});

/// The categories to offer first. Chosen when the page opens, so that none moves
/// under a finger.
final likelyCategoriesProvider = Provider.autoDispose<List<CategoryRow>>((ref) {
  final today = ref.watch(todayProvider);
  final history = ref.watch(_historyThenProvider(today));
  final categories = suggestedCategories(ref.watch(categoriesProvider).value);
  return [
    for (final id in likelyCategories(history ?? SpendingHistory.empty, [
      ...categories.keys,
    ], today: today))
      categories[id]!,
  ];
});

/// What the month would have left after a new expense that is not saved yet.
/// Always about the current month, whichever one is on the Month screen. Null
/// when nothing should be said.
final whatItLeavesProvider = Provider.autoDispose
    .family<
      WhatItLeaves?,
      ({int amount, Day day, int fromGoal, String? categoryId, int lending})
    >((ref, expense) {
      if (ref.watch(moneyFormatProvider).isHidden) return null;
      final choices = ref.watch(choicesProvider).value;
      if (!(choices?.wants(SuggestionKind.leaves) ?? false)) return null;
      return ref
          .watch(monthDataProvider(ref.watch(currentPeriodProvider)))
          .value
          ?.whatItLeaves(
            amount: expense.amount,
            day: expense.day,
            today: ref.watch(todayProvider),
            at: ref.read(clockProvider)().millisecondsSinceEpoch,
            fromGoal: expense.fromGoal,
            lending: expense.lending,
            categoryId: expense.categoryId,
          );
    });
