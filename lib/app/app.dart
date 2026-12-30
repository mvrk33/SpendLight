import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/db/database_home.dart';
import '../state/providers.dart';
import '../domain/look.dart';
import '../l10n/app_localizations.dart';
import '../state/language.dart';
import '../state/layout.dart';
import '../ui/dates.dart';
import '../ui/languages.dart';
import '../ui/palette_for.dart';
import '../ui/scripts.dart';
import '../ui/theme.dart';
import '../features/erase/erase_screen.dart';
import '../features/files/cloud_screen.dart';
import '../features/files/restore_screen.dart';
import '../features/lock/lock_screen.dart';
import '../features/setup/setup_screen.dart';
import '../state/lock.dart';
import 'event_counter_keeper.dart';
import 'home_widget_keeper.dart';
import 'housekeeper.dart';
import 'live_keeper.dart';
import 'month_keeper.dart';
import 'opening_light.dart';
import 'privacy_cover.dart';
import 'quick_add_keeper.dart';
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

  /// Stays while the app is locked, or it would flash in other colours each
  /// time. Only kept in memory, so a fresh start shows the usual one until the
  /// database is open.
  late Look _look;

  /// Letters of India have a font of their own and need higher lines.
  late Script _script;
  late ThemeData _light;
  late ThemeData _dark;

  @override
  void initState() {
    super.initState();
    writePlainDigits();
    _wear(const Look(), script: Script.latin);
  }

  void _wear(Look look, {required Script script}) {
    _look = look;
    _script = script;
    _light = themeFor(paletteFor(look, PaletteBase.day), script: script);
    _dark = themeFor(
      paletteFor(look, look.trueBlack ? PaletteBase.black : PaletteBase.night),
      script: script,
    );
  }

  /// What pages show, such as a month and past expenses, only leaves the memory
  /// together with them, and they only go when a frame is drawn. While the app
  /// is out of sight the phone asks for none, so this draws one of its own.
  void _clearPages() => scheduleMicrotask(() {
    final scheduler = SchedulerBinding.instance;
    if (mounted && !scheduler.framesEnabled) scheduler.scheduleWarmUpFrame();
  });

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // After everything was erased, the first page is the right one again.
    ref.listen(lockProvider, (_, lock) {
      if (!(lock.value?.isLocked ?? false)) return;
      // A message can name an amount, and would stay on top of the lock.
      _messenger.currentState
        ?..clearSnackBars()
        ..removeCurrentSnackBar();
      _clearPages();
    });
    ref.listen(needsSetupProvider, (_, needsSetup) {
      if (needsSetup.value ?? false) {
        // Nothing of the erased one stays, neither here nor in the bar.
        setState(() => _wear(const Look(), script: _script));
        _router.go('/month');
      }
    });
    final opened = ref.watch(openResultProvider);
    final result = opened.value;
    final lock = ref.watch(lockProvider).value;
    final needsSetup = result is DatabaseOpened
        ? ref.watch(needsSetupProvider).value
        : null;
    final language = ref.watch(chosenLanguageProvider);
    final locale = ref.watch(appLocaleProvider);
    final script = Script.of(locale.languageCode);
    if (script != _script) _wear(_look, script: script);
    if (result is DatabaseOpened) {
      final look = ref.watch(lookProvider).value;
      if (look != null && look != _look) _wear(look, script: script);
      // The bar would otherwise change right after the app has opened.
      ref.watch(tabLayoutProvider);
    }

    return MaterialApp.router(
      scaffoldMessengerKey: _messenger,
      onGenerateTitle: (context) => Texts.of(context).appName,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: Texts.localizationsDelegates,
      // Also for the calendar, which comes from Flutter.
      locale: locale,
      supportedLocales: dateRegions,
      theme: _light,
      darkTheme: _dark,
      themeMode: switch (_look.mode) {
        LookMode.system => ThemeMode.system,
        LookMode.light => ThemeMode.light,
        LookMode.dark => ThemeMode.dark,
      },
      // Some parts would change half a moment after the others.
      themeAnimationStyle: AnimationStyle.noAnimation,
      routerConfig: _router,
      // The gate sits above every page, so no link or restored page can show
      // anything before the database is open.
      builder: (context, page) => PrivacyCover(
        child: ReminderKeeper(
          router: _router,
          child: HomeWidgetKeeper(
            router: _router,
            child: EventCounterKeeper(
              router: _router,
              child: LiveKeeper(
                child: QuickAddKeeper(
                  child: Housekeeper(
                    child: MonthKeeper(
                      child: _gate(
                        page!,
                        lock,
                        opened,
                        needsSetup,
                        isReady: language.hasValue,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _gate(
    Widget page,
    AppLockState? lock,
    AsyncValue<OpenResult> opened,
    bool? needsSetup, {
    required bool isReady,
  }) {
    // Not a word before it is known in which language.
    final screen = !isReady
        ? null
        : lock?.isLocked ?? false
        ? _overlay(const LockScreen(eraseScreen: EraseScreen()))
        : _firstScreen(page, opened, needsSetup);
    return OpeningLight(
      isReady: screen != null,
      isInRoom: screen != null && screen != page,
      child: screen ?? const SizedBox.expand(),
    );
  }

  /// Null while there is nothing to show yet.
  Widget? _firstScreen(
    Widget page,
    AsyncValue<OpenResult> opened,
    bool? needsSetup,
  ) {
    if (opened.isLoading) return null;
    return switch (opened.value) {
      DatabaseOpened() => switch (needsSetup) {
        true => _overlay(
          const SetupScreen(
            restoreScreen: RestoreScreen(),
            cloudScreen: CloudScreen(signsInAtOnce: true),
          ),
        ),
        false =>
          ref.watch(tabLayoutProvider).isLoading &&
                  !ref.watch(tabLayoutProvider).hasValue
              ? null
              : page,
        null => null,
      },
      DatabaseLocked() => null,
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
  Widget build(BuildContext context) => HeroControllerScope.none(
    // One of these can follow another within a frame, and two may not share
    // what the app has for its own pages.
    child: Navigator(
      key: _navigator,
      onGenerateRoute: (_) =>
          MaterialPageRoute<void>(builder: (context) => widget.screen),
    ),
  );
}
