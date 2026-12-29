/// Remembers which category a note belongs to, and completes notes.
library;

import 'calendar.dart';
import 'indian_letters.dart';
import 'note_key.dart';
import 'spending_history.dart';
import 'starter_words.dart';
import 'suggestions.dart';

enum MemoryReason {
  /// There every time, or the last times when it used to be another one.
  always,

  /// Mostly there.
  mostly,

  /// A word everybody uses for it.
  word,
}

final class RememberedCategory {
  const RememberedCategory({
    required this.categoryId,
    required this.reason,
    required this.about,
    this.times = 0,
  });

  final String categoryId;
  final MemoryReason reason;

  /// The note as the user writes it, or the word.
  final String about;

  /// How often in a row, for [MemoryReason.always].
  final int times;

  /// What a No to it is stored under, with [SuggestionKind.notes].
  String get key => '${noteKey(about)} $categoryId';
}

const _completionDays = 180;
const _likelyDays = 60;

/// Notes that go on from what was typed, as they are usually written.
List<String> completeNote(
  SpendingHistory history,
  String typed, {
  required Day today,
}) {
  final start = noteKey(typed);
  if (start.length < 2) return const [];
  final found = <({String key, int count, Day latest})>[];
  for (final key in history.keys) {
    if (!key.startsWith(start) && !key.contains(' $start')) continue;
    final recent = history
        .withKey(key)
        .where((e) => today.daysSince(e.day) <= _completionDays);
    if (recent.length < 2) continue;
    found.add((key: key, count: recent.length, latest: recent.first.day));
  }
  if (found.length == 1 && found.single.key == start) return const [];
  found.sort((a, b) {
    final byCount = b.count.compareTo(a.count);
    return byCount != 0 ? byCount : b.latest.compareTo(a.latest);
  });
  return [for (final match in found.take(3)) history.labelOf(match.key)];
}

/// The category for [note], or null when it is not clear. [offered] are the
/// categories that may be suggested and [builtIn] finds a built-in one that
/// still has its own name.
///
/// A note counts once it was there twice. With [isOnceEnough] a single time does,
/// for places that only fill in the category and say which one it is.
RememberedCategory? categoryFor(
  SpendingHistory history,
  String note, {
  required Set<String> offered,
  required String? Function(String key) builtIn,
  bool isOnceEnough = false,
}) {
  final key = noteKey(note);
  if (key.isEmpty) return null;

  RememberedCategory? from(String remembered) {
    final past = [
      for (final expense in history.withKey(remembered))
        if (offered.contains(expense.categoryId)) expense,
    ];
    if (past.length < (isOnceEnough ? 1 : 2)) return null;
    final about = history.labelOf(remembered);
    final latest = past.first.categoryId!;
    // Of two different ones the later one is a correction.
    if (past.length < 2 ||
        past[1].categoryId == latest ||
        isOnceEnough && past.length == 2) {
      final times = past.takeWhile((e) => e.categoryId == latest).length;
      final count = past.where((e) => e.categoryId == latest).length;
      return RememberedCategory(
        categoryId: latest,
        // After a correction it was mostly something else.
        reason: times < past.length && count * 2 > past.length
            ? MemoryReason.mostly
            : MemoryReason.always,
        about: about,
        times: times,
      );
    }
    final last = past.take(7).toList();
    final counts = <String, int>{};
    for (final expense in last) {
      counts[expense.categoryId!] = (counts[expense.categoryId!] ?? 0) + 1;
    }
    for (final MapEntry(key: category, value: count) in counts.entries) {
      if (last.length >= 3 && count * 3 >= last.length * 2) {
        return RememberedCategory(
          categoryId: category,
          reason: MemoryReason.mostly,
          about: about,
        );
      }
    }
    return null;
  }

  final own = history.withKey(key);
  if (own.isNotEmpty) {
    final remembered = from(key);
    // Split between categories on purpose. A guess would be wrong half the time.
    if (remembered != null || own.length >= 3) return remembered;
  }
  // "petrol shell" goes on from "petrol", in whole words.
  final words = key.split(' ');
  for (var count = words.length - 1; count > 0; count--) {
    final start = words.take(count).join(' ');
    if (history.withKey(start).length >= (isOnceEnough ? 1 : 2)) {
      return from(start);
    }
  }
  String? category;
  String? word;
  for (final candidate in words) {
    final meant = starterWords[plainLetters(candidate)];
    if (meant == null) continue;
    if (category != null && category != meant) return null;
    (category, word) = (meant, candidate);
  }
  final id = category == null ? null : builtIn(category);
  return id == null || !offered.contains(id)
      ? null
      : RememberedCategory(
          categoryId: id,
          reason: MemoryReason.word,
          about: word!,
        );
}

/// The categories in [offered] that are used most these days, in its own order
/// where that is a draw.
List<String> likelyCategories(
  SpendingHistory history,
  List<String> offered, {
  required Day today,
}) {
  final counts = <String, int>{};
  for (final expense in history.newestFirst) {
    final id = expense.categoryId;
    if (id == null || today.daysSince(expense.day) > _likelyDays) continue;
    counts[id] = (counts[id] ?? 0) + 1;
  }
  return [...offered]..sort((a, b) {
    final byCount = (counts[b] ?? 0).compareTo(counts[a] ?? 0);
    return byCount != 0
        ? byCount
        : offered.indexOf(a).compareTo(offered.indexOf(b));
  });
}

/// The other expenses to offer moving too, after one was changed from [before]
/// to [after]: those of its month with the same note, still in the category it
/// was in. [unsorted] holds the categories that say nothing about what was
/// bought, such as cash.
List<String> othersToMove(
  Iterable<PastExpense> expenses, {
  required PastExpense before,
  required PastExpense after,
  required Set<String> unsorted,
}) {
  final PastExpense(categoryId: from) = before;
  final PastExpense(:key, :monthId, categoryId: to) = after;
  if (key.isEmpty || monthId != before.monthId) return const [];
  if (from == null || to == null || from == to) return const [];
  if (unsorted.contains(from) || unsorted.contains(to)) return const [];
  return [
    for (final expense in expenses)
      if (expense.id != after.id &&
          expense.monthId == monthId &&
          expense.key == key &&
          expense.categoryId == from)
        expense.id,
  ];
}
