import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/security/app_lock.dart';
import '../../data/security/device_auth.dart';
import '../../l10n/app_localizations.dart';
import '../../state/lock.dart';
import 'check_pin.dart';

/// Asks again who is there before something that cannot be undone. Closes with
/// true when it is the owner.
class ConfirmScreen extends ConsumerStatefulWidget {
  const ConfirmScreen({super.key});

  @override
  ConsumerState<ConfirmScreen> createState() => _ConfirmScreenState();
}

class _ConfirmScreenState extends ConsumerState<ConfirmScreen> {
  void _confirmed() {
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _askBiometrics() async {
    final result = await ref
        .read(deviceAuthProvider)
        .ask(Texts.of(context).confirmTitle, biometricOnly: true);
    if (result == DeviceAuthResult.success) _confirmed();
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final settings = ref.watch(lockProvider).value?.settings;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    texts.confirmTitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 24),
                  CheckPin(
                    check: (pin) async {
                      final result = await ref.read(appLockProvider).check(pin);
                      if (result is PinRight) _confirmed();
                      return result;
                    },
                  ),
                  if (settings?.useBiometrics ?? false)
                    TextButton(
                      onPressed: _askBiometrics,
                      child: Text(texts.useBiometrics),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
