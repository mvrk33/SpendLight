import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/security/app_lock.dart';
import '../data/security/device_auth.dart';
import '../data/security/steady_clock.dart';
import '../domain/lock_rules.dart';
import '../l10n/app_localizations.dart';
import 'providers.dart';

final appLockProvider = Provider((ref) => AppLock(ref.watch(keyVaultProvider)));

final steadyClockProvider = Provider<SteadyClock>((ref) => phoneClock);

final deviceAuthProvider = Provider<DeviceAuth>((ref) => PlatformDeviceAuth());

DeviceAuthWords deviceAuthWords(Texts texts) => (
  title: texts.deviceAuthTitle,
  hint: texts.deviceAuthHint,
  cancel: texts.cancel,
);

final class AppLockState {
  const AppLockState({
    required this.isLocked,
    this.settings,
    this.isBroken = false,
  });

  static const none = AppLockState(isLocked: false);

  final bool isLocked;

  /// Null when no lock is set, or when it cannot be read.
  final LockSettings? settings;

  /// A lock is set but the phone cannot read it, so no PIN can be checked. The
  /// owner has to use the phone's own lock.
  final bool isBroken;

  bool get hasLock => settings != null || isBroken;
}

final lockProvider = AsyncNotifierProvider<LockNotifier, AppLockState>(
  LockNotifier.new,
);

/// Decides whether the app is open. While it is locked the database is closed
/// and no page is built.
class LockNotifier extends AsyncNotifier<AppLockState> {
  DateTime? _leftAt;

  /// The same moment on a clock that nobody can set.
  Future<SteadyMoment?>? _leftSteady;
  var _delay = Duration.zero;
  Timer? _timer;
  var _systemScreens = 0;

  AppLock get _lock => ref.read(appLockProvider);

  @visibleForTesting
  DateTime clock() => DateTime.now();

  @override
  Future<AppLockState> build() async {
    final listener = AppLifecycleListener(onHide: _onHide, onShow: _onShow);
    ref.onDispose(() {
      listener.dispose();
      _timer?.cancel();
    });

    final home = await ref.watch(databaseHomeProvider.future);
    if (!await home.hasDatabase()) {
      // iOS keeps secrets after the app is removed. A PIN from an earlier
      // install protects nothing and must not greet a new one.
      await _lock.remove();
      return AppLockState.none;
    }
    try {
      final settings = await _lock.settings();
      return AppLockState(isLocked: settings != null, settings: settings);
    } on Object {
      return const AppLockState(isLocked: true, isBroken: true);
    }
  }

  void _onHide() {
    _timer?.cancel();
    final settings = state.value?.settings;
    if (settings == null || state.value!.isLocked) return;
    _leftAt = clock();
    _leftSteady = _steadyNow();
    // A file picker opened from here may take a while, but not forever.
    const longest = Duration(minutes: 5);
    _delay = _systemScreens > 0 && settings.delay < longest
        ? longest
        : settings.delay;
    if (_delay == Duration.zero) {
      _close();
    } else {
      // Also closes the database when nobody comes back.
      _timer = Timer(_delay, _close);
    }
  }

  void _onShow() {
    _timer?.cancel();
    final leftAt = _leftAt;
    _leftAt = null;
    final settings = state.value?.settings;
    if (leftAt == null || settings == null) return;
    if (shouldLock(leftAt: leftAt, now: clock(), delay: _delay)) {
      _close();
    } else {
      unawaited(_checkSteady(_leftSteady, _delay));
    }
  }

  Future<SteadyMoment?> _steadyNow() async {
    try {
      return await ref.read(steadyClockProvider)();
    } on Object {
      return null;
    }
  }

  /// The time of day can be set back while the app is away.
  Future<void> _checkSteady(Future<SteadyMoment?>? then, Duration delay) async {
    final left = await then;
    final now = await _steadyNow();
    if (left == null || now == null || !ref.mounted) return;
    final away = Duration(milliseconds: now.elapsed - left.elapsed);
    if (now.boot != left.boot || away.isNegative || away >= delay) _close();
  }

  void _close() {
    _timer?.cancel();
    final current = state.value;
    if (current == null || current.settings == null) return;
    state = AsyncData(AppLockState(isLocked: true, settings: current.settings));
  }

  void _open(LockSettings? settings) {
    state = AsyncData(AppLockState(isLocked: false, settings: settings));
    // The check can finish after the app was left. It then counts as left now.
    final phase = WidgetsBinding.instance.lifecycleState;
    if (phase == AppLifecycleState.hidden ||
        phase == AppLifecycleState.paused) {
      _onHide();
    }
  }

  /// Keeps the app open while a screen of the phone itself is in front, such as
  /// a file picker the user opened from here.
  Future<T> duringSystemScreen<T>(Future<T> Function() action) async {
    _systemScreens++;
    try {
      return await action();
    } finally {
      _systemScreens--;
    }
  }

  Future<PinResult> unlockWithPin(String pin) async {
    final result = await _lock.check(pin);
    if (result is PinRight) _open(state.value?.settings);
    return result;
  }

  Future<DeviceAuthResult> unlockWithBiometrics(Texts texts) async {
    final settings = state.value?.settings;
    if (settings == null || !settings.useBiometrics) {
      return DeviceAuthResult.unavailable;
    }
    final result = await ref
        .read(deviceAuthProvider)
        .ask(
          texts.unlockReason,
          biometricOnly: true,
          words: deviceAuthWords(texts),
        );
    if (result == DeviceAuthResult.success) {
      await _lock.clearTries();
      _open(settings);
    }
    return result;
  }

  /// Sets or replaces the PIN and leaves the app open. The caller must have
  /// checked who is asking.
  Future<void> setPin(String pin, {LockSettings? settings}) async {
    final next =
        settings ??
        state.value?.settings ??
        const LockSettings(useBiometrics: false, delay: Duration(minutes: 1));
    await _lock.setPin(pin, next);
    _open(next.withDigits(pin.length));
  }

  Future<void> change(LockSettings settings) async {
    await _lock.change(settings);
    _open(settings.withDigits(state.value?.settings?.digits ?? longPin));
  }

  Future<void> remove() async {
    await _lock.remove();
    _open(null);
  }
}

/// Opens a page, after asking for the PIN when there is one.
Future<void> openAfterConfirming(
  BuildContext context,
  WidgetRef ref,
  String path,
) async {
  if (ref.read(lockProvider).value?.hasLock ?? false) {
    final isOwner = await context.push<bool>('/confirm') ?? false;
    if (!isOwner) return;
  }
  if (context.mounted) await context.push(path);
}
