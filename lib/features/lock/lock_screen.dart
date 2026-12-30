import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/security/device_auth.dart';
import '../../l10n/app_localizations.dart';
import '../../state/lock.dart';
import '../../ui/app_page.dart';
import '../../ui/buttons.dart';
import '../../ui/lamp_page.dart';
import '../../ui/pin_pad.dart';
import 'check_pin.dart';

/// Stands in front of everything while the app is locked. It shows nothing
/// about the user's money, because the database is not even open.
///
/// It is a [Scaffold] for the messages that only come once the app is locked,
/// such as that an import was interrupted.
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({required this.eraseScreen, super.key});

  /// Opened when the PIN is forgotten and the phone has no lock of its own.
  final Widget eraseScreen;

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  late final AppLifecycleListener _lifecycle;
  var _isChoosing = false;
  var _isAsking = false;
  var _isResetting = false;
  var _askWhenBack = false;
  var _light = LampSign.resting;

  /// Whether the keys are there, and not the sign for the finger.
  var _showsPin = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      // Whoever comes back has to show again that the phone is theirs.
      onHide: () {
        // Whoever comes back is asked for the finger again.
        // Not after the phone's own page for a forgotten PIN.
        _askWhenBack = !_isResetting;
        if (!_isChoosing) return;
        setState(() {
          _isChoosing = false;
          _light = LampSign.resting;
        });
      },
      onResume: () {
        if (_askWhenBack && !_isChoosing && !_isResetting) _askBiometrics();
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Locking can happen while the app is away. Asking then would fail.
      final state = WidgetsBinding.instance.lifecycleState;
      if (state == null || state == AppLifecycleState.resumed) {
        _askBiometrics();
      } else {
        _askWhenBack = true;
      }
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _askBiometrics() async {
    _askWhenBack = false;
    final settings = ref.read(lockProvider).value?.settings;
    if (_isAsking || settings == null || !settings.useBiometrics) return;
    _isAsking = true;
    try {
      // A prompt of a page that is gone can take a moment to end.
      var result = DeviceAuthResult.busy;
      for (var tries = 0; tries < 10; tries++) {
        result = await ref
            .read(lockProvider.notifier)
            .unlockWithBiometrics(Texts.of(context));
        if (result != DeviceAuthResult.busy) break;
        await Future<void>.delayed(const Duration(milliseconds: 300));
        if (!mounted) return;
      }
      if (result != DeviceAuthResult.success && mounted) {
        setState(() => _showsPin = true);
      }
    } finally {
      _isAsking = false;
    }
  }

  Future<void> _forgot() async {
    if (_isResetting) return;
    _isResetting = true;
    try {
      await _reset();
    } finally {
      _isResetting = false;
    }
  }

  Future<void> _reset() async {
    final texts = Texts.of(context);
    final device = ref.read(deviceAuthProvider);
    if (await device.hasScreenLock()) {
      final result = await device.ask(
        texts.resetReason,
        biometricOnly: false,
        words: deviceAuthWords(texts),
      );
      if (result == DeviceAuthResult.success && mounted) {
        setState(() {
          _isChoosing = true;
          _light = LampSign.resting;
        });
      }
      return;
    }
    if (!mounted) return;
    final erase = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(texts.noScreenLockTitle),
        content: Text(texts.noScreenLockBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(texts.erase),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(texts.back),
          ),
        ],
      ),
    );
    if ((erase ?? false) && mounted) {
      await Navigator.push(
        context,
        AppPage(child: widget.eraseScreen).createRoute(context),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.transparent,
    resizeToAvoidBottomInset: false,
    body: _page(context),
  );

  Widget _page(BuildContext context) {
    final texts = Texts.of(context);
    final lock = ref.watch(lockProvider).value;

    if (_isChoosing) {
      return LampPage(
        key: const ValueKey('choosing'),
        title: texts.setPin,
        light: _light,
        content: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: ChoosePin(
            onLight: (light) => setState(() => _light = light),
            onChosen: (pin) => ref.read(lockProvider.notifier).setPin(pin),
          ),
        ),
      );
    }
    if (lock?.isBroken ?? false) {
      return LampPage(
        key: const ValueKey('broken'),
        title: texts.lockBrokenTitle,
        text: texts.lockBroken,
        light: LampSign.off,
        footer: MainButton(texts.useScreenLock, height: 56, onPressed: _forgot),
      );
    }
    return LampPage(
      key: const ValueKey('locked'),
      title: texts.lockTitle,
      text: lock?.settings?.useBiometrics ?? false
          ? texts.touchOrPin
          : texts.enterPin,
      light: _light,
      content: Padding(
        padding: const EdgeInsets.only(top: 18),
        child: FingerOrPin(
          showsPin: _showsPin || !(lock?.settings?.useBiometrics ?? false),
          onFinger: _askBiometrics,
          onPin: () => setState(() => _showsPin = true),
          pin: CheckPin(
            check: ref.read(lockProvider.notifier).unlockWithPin,
            onLight: (light) => setState(() => _light = light),
            onBiometrics: lock?.settings?.useBiometrics ?? false
                ? _askBiometrics
                : null,
          ),
        ),
      ),
      link: LinkButton(texts.forgotPin, onPressed: _forgot),
      footer: LampNote(texts.lockNote),
    );
  }
}
