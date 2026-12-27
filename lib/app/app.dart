import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/db/database_home.dart';
import '../state/providers.dart';
import '../data/stores/settings_store.dart';
import '../l10n/app_localizations.dart';
import '../ui/palette.dart';
import '../ui/theme.dart';
import 'recovery_screen.dart';
import 'router.dart';

class SpendlightApp extends ConsumerStatefulWidget {
  const SpendlightApp({super.key});

  @override
  ConsumerState<SpendlightApp> createState() => _SpendlightAppState();
}

class _SpendlightAppState extends ConsumerState<SpendlightApp> {
  final _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final opened = ref.watch(openResultProvider);
    final result = opened.value;
    final choice = result is DatabaseOpened
        ? ref.watch(themeChoiceProvider).value ?? ThemeChoice.system
        : ThemeChoice.system;

    return MaterialApp.router(
      onGenerateTitle: (context) => Texts.of(context).appName,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: Texts.localizationsDelegates,
      supportedLocales: Texts.supportedLocales,
      theme: themeFor(Palette.day),
      darkTheme: themeFor(
        choice == ThemeChoice.black ? Palette.black : Palette.night,
      ),
      themeMode: switch (choice) {
        ThemeChoice.system => ThemeMode.system,
        ThemeChoice.light => ThemeMode.light,
        ThemeChoice.dark || ThemeChoice.black => ThemeMode.dark,
      },
      routerConfig: _router,
      // The gate sits above every page, so no link or restored page can show
      // anything before the database is open.
      builder: (context, page) {
        if (opened.isLoading) return const Scaffold();
        return switch (result) {
          DatabaseOpened() => page!,
          DatabaseUnreadable(:final reason) => _overlay(
            RecoveryScreen(reason: reason),
          ),
          null => _overlay(
            const RecoveryScreen(reason: UnreadableReason.keyUnavailable),
          ),
        };
      },
    );
  }

  /// Dialogs need a navigator, and the router's own is not shown here.
  Widget _overlay(Widget screen) => Navigator(
    onGenerateRoute: (_) =>
        MaterialPageRoute<void>(builder: (context) => screen),
  );
}
