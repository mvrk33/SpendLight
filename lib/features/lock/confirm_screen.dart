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
            texts.confirmTitle,
            biometricOnly: true,
            words: deviceAuthWords(texts),
          );
      if (result == DeviceAuthResult.success) _confirmed();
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
      title: texts.confirmTitle,
      light: _light,
      content: Padding(
        padding: const EdgeInsets.only(top: 22),
        child: CheckPin(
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
    );
  }
}
