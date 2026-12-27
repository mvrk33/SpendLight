import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/security/device_auth.dart';
import '../../l10n/app_localizations.dart';
import '../../state/lock.dart';
import '../../ui/page_width.dart';
import '../../ui/pin_pad.dart';
import 'check_pin.dart';

/// Stands in front of everything while the app is locked. It shows nothing
/// about the user's money, because the database is not even open.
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
  var _askWhenBack = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      // Whoever comes back has to show again that the phone is theirs.
      onHide: () => setState(() => _isChoosing = false),
      onResume: () {
        if (_askWhenBack) _askBiometrics();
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
      // The PIN stays available whatever the outcome.
      await ref
          .read(lockProvider.notifier)
          .unlockWithBiometrics(Texts.of(context).unlockReason);
    } finally {
      _isAsking = false;
    }
  }

  Future<void> _forgot() async {
    final texts = Texts.of(context);
    final device = ref.read(deviceAuthProvider);
    if (await device.hasScreenLock()) {
      final result = await device.ask(texts.resetReason, biometricOnly: false);
      if (result == DeviceAuthResult.success && mounted) {
        setState(() => _isChoosing = true);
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
        MaterialPageRoute<void>(
          builder: (context) => PageWidth(child: widget.eraseScreen),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final lock = ref.watch(lockProvider).value;
    final isBroken = lock?.isBroken ?? false;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: _isChoosing
                  ? ChoosePin(
                      onChosen: (pin) =>
                          ref.read(lockProvider.notifier).setPin(pin),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            texts.lockTitle,
                            textAlign: TextAlign.center,
                            style: styles.headlineSmall,
                          ),
                        ),
                        const SizedBox(height: 24),
                        if (isBroken) ...[
                          Text(texts.lockBroken, style: styles.bodyLarge),
                          const SizedBox(height: 24),
                          FilledButton(
                            onPressed: _forgot,
                            child: Text(texts.useScreenLock),
                          ),
                        ] else ...[
                          CheckPin(
                            check: ref
                                .read(lockProvider.notifier)
                                .unlockWithPin,
                          ),
                          const SizedBox(height: 16),
                          if (lock?.settings?.useBiometrics ?? false)
                            TextButton(
                              onPressed: _askBiometrics,
                              child: Text(texts.useBiometrics),
                            ),
                          TextButton(
                            onPressed: _forgot,
                            child: Text(texts.forgotPin),
                          ),
                        ],
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
