import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../data/stores/activity_store.dart';
import '../domain/activity_search.dart';
import '../domain/suggestions.dart';
import '../l10n/app_localizations.dart';
import '../ui/category_look.dart';
import 'providers.dart';
import 'suggestions.dart';

final activityStoreProvider = Provider(
  (ref) => ActivityStore(ref.watch(databaseProvider)),
);

/// The words of the app, for what reads them outside of a page.
final _textsProvider = Provider<Texts>(
  (ref) => lookupTexts(
    basicLocaleListResolution([
      ref.watch(deviceLocaleProvider),
    ], Texts.supportedLocales),
  ),
);

/// What typed text asks for.
final _searchProvider = Provider.autoDispose.family<ActivitySearch, String>((
  ref,
  text,
) {
  final texts = ref.watch(_textsProvider);
  final format = ref.watch(moneyFormatProvider);
  final months = DateFormat.MMMM(texts.localeName);
  Set<String> words(String list) => {
    for (final word in list.split(',')) word.trim(),
  };
  return parseSearch(
    text,
    categories: {
      for (final category in ref.watch(allCategoriesProvider).value ?? const [])
        category.id: categoryName(
          texts,
          name: category.name,
          builtIn: category.builtIn,
        ),
    },
    months: [
      for (var month = 1; month <= 12; month++)
        months.format(DateTime.utc(2000, month)),
    ],
    over: words(texts.searchOver),
    under: words(texts.searchUnder),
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
