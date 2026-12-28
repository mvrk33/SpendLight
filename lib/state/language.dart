import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/language_store.dart';
import '../l10n/app_localizations.dart';
import '../ui/languages.dart';
import 'providers.dart';

final languageStoreProvider = Provider<LanguageStore>(
  (ref) => const PlatformLanguageStore(),
);

/// Null for the language of the phone. Known before the database is open.
final chosenLanguageProvider = AsyncNotifierProvider<ChosenLanguage, String?>(
  ChosenLanguage.new,
);

class ChosenLanguage extends AsyncNotifier<String?> {
  @override
  Future<String?> build() async {
    // Read again when the settings of Android have changed it.
    ref.watch(phoneLocalesProvider);
    try {
      // The app waits for this. Opening in the wrong language is better than not
      // opening.
      return await ref
          .watch(languageStoreProvider)
          .read()
          .timeout(const Duration(seconds: 2));
    } on Object {
      return null;
    }
  }

  Future<void> choose(String? language) async {
    await ref.read(languageStoreProvider).write(language);
    if (ref.mounted) state = AsyncData(language);
  }
}

/// What the app speaks, and the region it writes dates for.
final appLocaleProvider = Provider<Locale>(
  (ref) => appLocale(
    chosen: ref.watch(chosenLanguageProvider).value,
    phone: ref.watch(phoneLocalesProvider),
    country: ref.watch(deviceLocaleProvider).countryCode,
  ),
);

/// The words of the app, for what reads them outside of a page.
final textsProvider = Provider<Texts>(
  (ref) => lookupTexts(ref.watch(appLocaleProvider)),
);
