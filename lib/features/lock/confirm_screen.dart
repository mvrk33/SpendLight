import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/security/app_lock.dart';
import '../../data/security/device_auth.dart';
import '../../l10n/app_localizations.dart';
import '../../state/lock.dart';
import '../../ui/lamp_page.dart';
import 'check_pin.dart';

/// Asks again who is there before something that cannot be undone. Closes with
/// true when it is the owner.
class ConfirmScreen extends ConsumerStatefulWidget {
  const ConfirmScreen({super.key});

  @override
  ConsumerState<ConfirmScreen> createState() => _ConfirmScreenState();
}

class _ConfirmScreenState extends ConsumerState<ConfirmScreen> {
  var _light = LampSign.resting;
  var _isAsking = false;
  late var _showsPin = !_usesBiometrics;

  bool get _usesBiometrics =>
      ref.read(lockProvider).value?.settings?.useBiometrics ?? false;

  AppLifecycleListener? _lifecycle;

  @override
  void initState() {
    super.initState();
    if (_usesBiometrics) {
      // Leaving ends the prompt. Whoever is back in time is asked again.
      var wasAway = false;
      _lifecycle = AppLifecycleListener(
        onHide: () => wasAway = true,
        onResume: () {
          if (wasAway) _askBiometrics();
          wasAway = false;
        },
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _askBiometrics();
      });
    }
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    super.dispose();
  }

  void _confirmed() {
    // The answer can come after the page was left, or a second time. Closing
    // then would take away the page below.
    if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
      Navigator.pop(context, true);
    }
  }

  Future<void> _askBiometrics() async {
    if (_isAsking) return;
    _isAsking = true;
    final texts = Texts.of(context);
    try {
      final result = await ref
          .read(deviceAuthProvider)
          .ask(
            // The title says already what to do.
            texts.appName,
            biometricOnly: true,
            // The app may be locked by then, and this page gone.
            staysOnLeaving: false,
            words: deviceAuthWords(texts),
          );
      if (result == DeviceAuthResult.success) {
        _confirmed();
      } else if (mounted) {
        setState(() => _showsPin = true);
      }
    } finally {
      _isAsking = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final settings = ref.watch(lockProvider).value?.settings;
    return LampPage(
      bar: LampBar(
        onBack: () => Navigator.maybePop(context),
        backLabel: texts.back,
      ),
      title: _showsPin ? texts.confirmTitle : texts.deviceAuthTitle,
      light: _light,
      content: Padding(
        padding: const EdgeInsets.only(top: 22),
        child: FingerOrPin(
          showsPin: _showsPin,
          onFinger: _askBiometrics,
          onPin: () => setState(() => _showsPin = true),
          pin: CheckPin(
            onLight: (light) => setState(() => _light = light),
            onBiometrics: settings?.useBiometrics ?? false
                ? _askBiometrics
                : null,
            check: (pin) async {
              final result = await ref.read(appLockProvider).check(pin);
              if (result is PinRight) _confirmed();
              return result;
            },
          ),
        ),
      ),
    );
  }
}
