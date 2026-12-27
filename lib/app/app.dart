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
import 'reminder_keeper.dart';
import 'router.dart';

class SpendlightApp extends ConsumerStatefulWidget {
  const SpendlightApp({super.key});

  @override
  ConsumerState<SpendlightApp> createState() => _SpendlightAppState();
}

class _SpendlightAppState extends ConsumerState<SpendlightApp> {
  final _router = createRouter();
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // After everything was erased, the first page is the right one again.
    ref.listen(lockProvider, (_, lock) {
      // A message can name an amount, and would stay on top of the lock.
      if (lock.value?.isLocked ?? false) {
        _messenger.currentState
          ?..clearSnackBars()
          ..removeCurrentSnackBar();
      }
    });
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
      scaffoldMessengerKey: _messenger,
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
      builder: (context, page) => PrivacyCover(
        child: ReminderKeeper(
          router: _router,
          child: _gate(page!, lock, opened, needsSetup),
        ),
      ),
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
  Widget _overlay(Widget screen) => _OwnNavigator(
    // A new one for each screen, or the first would stay on show.
    key: ValueKey((
      screen.runtimeType,
      screen is RecoveryScreen ? screen.reason : null,
    )),
    screen: screen,
  );
}

/// Pages outside the router. The phone's back button only knows the router, so
/// this listens to it as well.
class _OwnNavigator extends StatefulWidget {
  const _OwnNavigator({required this.screen, super.key});

  final Widget screen;

  @override
  State<_OwnNavigator> createState() => _OwnNavigatorState();
}

class _OwnNavigatorState extends State<_OwnNavigator>
    with WidgetsBindingObserver {
  final _navigator = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Future<bool> didPopRoute() async =>
      await _navigator.currentState?.maybePop() ?? false;

  @override
  Widget build(BuildContext context) => Navigator(
    key: _navigator,
    onGenerateRoute: (_) =>
        MaterialPageRoute<void>(builder: (context) => widget.screen),
  );
}
