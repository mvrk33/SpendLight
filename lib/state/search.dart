import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../data/stores/activity_store.dart';
import '../domain/activity_search.dart';
import '../domain/models.dart';
import '../domain/suggestions.dart';
import '../l10n/app_localizations.dart';
import '../ui/category_look.dart';
import '../ui/debt_words.dart';
import 'language.dart';
import 'providers.dart';
import 'suggestions.dart';

final activityStoreProvider = Provider(
  (ref) => ActivityStore(ref.watch(databaseProvider)),
);

/// What typed text asks for.
final _searchProvider = Provider.autoDispose.family<ActivitySearch, String>((
  ref,
  text,
) {
  final texts = ref.watch(textsProvider);
  final format = ref.watch(moneyFormatProvider);
  // Many people type English words whatever they read.
  final english = lookupTexts(const Locale('en'));
  Set<String> words(String list) => {
    for (final word in list.split(',')) word.trim(),
  };
  return parseSearch(
    text,
    categories: {
      for (final category in ref.watch(allCategoriesProvider).value ?? const [])
        category.id: {
          for (final texts in [texts, english])
            categoryName(texts, name: category.name, builtIn: category.builtIn),
        }.join(' '),
    },
    kinds: {
      for (final (kind, move) in const [
        (LogKind.lent, DebtMoveKind.lent),
        (LogKind.gotBack, DebtMoveKind.gotBack),
        (LogKind.borrowed, DebtMoveKind.borrowed),
        (LogKind.paidBack, DebtMoveKind.paidBack),
      ])
        kind: '${debtName(texts, move)} ${debtName(english, move)}',
    },
    months: [
      for (final language in {texts.localeName, english.localeName})
        for (var month = 1; month <= 12; month++)
          DateFormat.MMMM(language).format(DateTime.utc(2000, month)),
    ],
    over: {...words(texts.searchOver), ...words(english.searchOver)},
    under: {...words(texts.searchUnder), ...words(english.searchUnder)},
    amountOf: format.isHidden ? null : format.parse,
  );
});

/// What a search finds. Every page keeps its own text and limit, and grows the
/// limit while scrolling, so that two pages never change each other. Until a
/// longer list is read, a page goes on showing the shorter one.
///
/// Not for text without words: that is the whole list.
final activitySearchProvider = StreamProvider.autoDispose
    .family<ActivityFound, ({String text, int limit})>((ref, asked) {
      final calendar = ref.watch(calendarProvider).value;
      // Without the names of the categories it would find too little.
      if (calendar == null || !ref.watch(allCategoriesProvider).hasValue) {
        return const Stream.empty();
      }
      return ref
          .watch(activityStoreProvider)
          .watchSearch(
            ref.watch(_searchProvider(asked.text)),
            calendar: calendar,
            today: ref.watch(todayProvider),
            limit: asked.limit,
          );
    });

/// Notes to search for with one tap. The label is shown and the key is searched
/// for, which finds every spelling.
final oftenSearchedProvider =
    Provider.autoDispose<List<({String key, String label})>>((ref) {
      final choices = ref.watch(choicesProvider).value;
      if (!(choices?.wants(SuggestionKind.notes) ?? false)) return const [];
      final history = ref.watch(historyProvider).value;
      return history == null
          ? const []
          : oftenUsedNotes(history, today: ref.watch(todayProvider));
    });
