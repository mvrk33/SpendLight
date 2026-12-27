import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/security/app_lock.dart';
import '../../l10n/app_localizations.dart';
import '../../state/lock.dart';
import '../../ui/pin_pad.dart';

/// Turns the lock on, off, or changes it. Whoever opens this has already
/// confirmed who they are when a lock was set.
class LockSettingsScreen extends ConsumerStatefulWidget {
  const LockSettingsScreen({super.key});

  @override
  ConsumerState<LockSettingsScreen> createState() => _LockSettingsScreenState();
}

class _LockSettingsScreenState extends ConsumerState<LockSettingsScreen> {
  var _isChoosing = false;
  bool? _hasBiometrics;
  bool? _hasScreenLock;

  @override
  void initState() {
    super.initState();
    _checkDevice();
  }

  Future<void> _checkDevice() async {
    final device = ref.read(deviceAuthProvider);
    final biometrics = await device.hasBiometrics();
    final screenLock = await device.hasScreenLock();
    if (!mounted) return;
    setState(() {
      _hasBiometrics = biometrics;
      _hasScreenLock = screenLock;
    });
  }

  Future<void> _setPin(String pin) async {
    final isNew = !(ref.read(lockProvider).value?.hasLock ?? false);
    await ref
        .read(lockProvider.notifier)
        .setPin(
          pin,
          settings: isNew
              ? LockSettings(
                  useBiometrics: _hasBiometrics ?? false,
                  delay: const Duration(minutes: 1),
                )
              : null,
        );
    if (mounted) setState(() => _isChoosing = false);
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final lock = ref.read(lockProvider.notifier);
    final settings = ref.watch(lockProvider).value?.settings;

    if (_isChoosing) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) setState(() => _isChoosing = false);
        },
        child: Scaffold(
          appBar: AppBar(title: Text(texts.appLock)),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: ChoosePin(onChosen: _setPin),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(texts.appLock)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Text(texts.lockIntro, style: styles.bodyMedium),
                if (_hasScreenLock case final hasLock?)
                  Text(
                    hasLock ? texts.forgottenNote : texts.noScreenLockNote,
                    style: styles.bodyMedium,
                  ),
              ],
            ),
          ),
          if (settings == null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: FilledButton(
                onPressed: () => setState(() => _isChoosing = true),
                child: Text(texts.setPin),
              ),
            )
          else ...[
            if (_hasBiometrics ?? false)
              SwitchListTile(
                value: settings.useBiometrics,
                onChanged: (use) => lock.change(
                  LockSettings(useBiometrics: use, delay: settings.delay),
                ),
                title: Text(texts.useBiometrics, style: styles.bodyLarge),
                subtitle: Text(texts.biometricsHint, style: styles.labelMedium),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(texts.lockAfter, style: styles.titleMedium),
            ),
            RadioGroup<Duration>(
              groupValue: settings.delay,
              onChanged: (delay) => lock.change(
                LockSettings(
                  useBiometrics: settings.useBiometrics,
                  delay: delay!,
                ),
              ),
              child: Column(
                children: [
                  for (final (delay, name) in [
                    (Duration.zero, texts.lockNow),
                    (const Duration(minutes: 1), texts.lockMinute),
                    (const Duration(minutes: 5), texts.lockFive),
                  ])
                    RadioListTile(
                      value: delay,
                      title: Text(name, style: styles.bodyLarge),
                    ),
                ],
              ),
            ),
            const Divider(),
            ListTile(
              onTap: () => setState(() => _isChoosing = true),
              title: Text(texts.changePin, style: styles.bodyLarge),
            ),
            ListTile(
              onTap: lock.remove,
              title: Text(texts.turnOffLock, style: styles.bodyLarge),
            ),
          ],
        ],
      ),
    );
  }
}
