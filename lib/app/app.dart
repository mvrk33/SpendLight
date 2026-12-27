import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/db/database_home.dart';
import '../state/providers.dart';
import '../data/stores/settings_store.dart';
import '../l10n/app_localizations.dart';
import '../ui/palette.dart';
import '../ui/theme.dart';
import '../features/erase/erase_screen.dart';
import '../features/files/restore_screen.dart';
import '../features/lock/lock_screen.dart';
import '../features/setup/setup_screen.dart';
import '../state/lock.dart';
import 'privacy_cover.dart';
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
    // After everything was erased, the first page is the right one again.
    ref.listen(needsSetupProvider, (_, needsSetup) {
      if (needsSetup.value ?? false) _router.go('/month');
    });
    final opened = ref.watch(openResultProvider);
    final result = opened.value;
    final lock = ref.watch(lockProvider).value;
    final needsSetup = result is DatabaseOpened
        ? ref.watch(needsSetupProvider).value
        : null;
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
      builder: (context, page) =>
          PrivacyCover(child: _gate(page!, lock, opened, needsSetup)),
    );
  }

  Widget _gate(
    Widget page,
    AppLockState? lock,
    AsyncValue<OpenResult> opened,
    bool? needsSetup,
  ) {
    if (lock?.isLocked ?? false) {
      return _overlay(const LockScreen(eraseScreen: EraseScreen()));
    }
    if (opened.isLoading) return const Scaffold();
    return switch (opened.value) {
      DatabaseOpened() => switch (needsSetup) {
        true => _overlay(const SetupScreen(restoreScreen: RestoreScreen())),
        false => page,
        null => const Scaffold(),
      },
      DatabaseLocked() => const Scaffold(),
      DatabaseUnreadable(:final reason) => _overlay(
        RecoveryScreen(reason: reason),
      ),
      null => _overlay(
        const RecoveryScreen(reason: UnreadableReason.keyUnavailable),
      ),
    };
  }

  /// Dialogs need a navigator, and the router's own is not shown here.
  Widget _overlay(Widget screen) => Navigator(
    // A new one for each screen, or the first would stay on show.
    key: ValueKey((
      screen.runtimeType,
      screen is RecoveryScreen ? screen.reason : null,
    )),
    onGenerateRoute: (_) =>
        MaterialPageRoute<void>(builder: (context) => screen),
  );
}
