import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/security/app_lock.dart';
import '../../l10n/app_localizations.dart';
import '../../state/lock.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/lamp_page.dart';
import '../../ui/large_text.dart';
import '../../ui/list_row.dart';
import '../../ui/palette.dart';
import '../../ui/pin_pad.dart';
import '../../ui/section_header.dart';
import '../../ui/text_styles.dart';
import '../../ui/balanced_text.dart';

/// Turns the lock on, off, or changes it. Whoever opens this has already
/// confirmed who they are when a lock was set.
class LockSettingsScreen extends ConsumerStatefulWidget {
  const LockSettingsScreen({super.key});

  @override
  ConsumerState<LockSettingsScreen> createState() => _LockSettingsScreenState();
}

class _LockSettingsScreenState extends ConsumerState<LockSettingsScreen> {
  var _isChoosing = false;
  var _light = LampSign.resting;
  bool? _hasBiometrics;
  bool? _hasScreenLock;

  @override
  void initState() {
    super.initState();
    _checkDevice();
  }

  void _choose(bool isChoosing) => setState(() {
    _isChoosing = isChoosing;
    _light = LampSign.resting;
  });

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
    if (mounted) _choose(false);
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final lock = ref.read(lockProvider.notifier);
    final settings = ref.watch(lockProvider).value?.settings;

    if (_isChoosing) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _choose(false);
        },
        child: LampPage(
          bar: LampBar(onBack: () => _choose(false), backLabel: texts.back),
          title: settings == null ? texts.setPin : texts.changePin,
          light: _light,
          content: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: ChoosePin(
              onTyped: (digits) =>
                  setState(() => _light = LampSign.lightFor(digits)),
              onChosen: _setPin,
            ),
          ),
        ),
      );
    }

    final note = switch (_hasScreenLock) {
      true => texts.forgottenNote,
      false => texts.noScreenLockNote,
      null => null,
    };
    return HeroPage(
      title: texts.appLock,
      space: 30,
      hero: _LockState(isOn: settings != null),
      footer: settings == null
          ? MainButton(texts.setPin, height: 56, onPressed: () => _choose(true))
          : null,
      slivers: [
        SliverList.list(
          children: [
            const SizedBox(height: 14),
            if (settings != null) ...[
              GroupTitle(texts.lockAfter),
              RadioGroup<Duration>(
                groupValue: settings.delay,
                onChanged: (delay) => lock.change(
                  LockSettings(
                    useBiometrics: settings.useBiometrics,
                    delay: delay!,
                  ),
                ),
                child: GroupedList(
                  lineStart: 17,
                  children: [
                    for (final (delay, name) in [
                      (Duration.zero, texts.lockNow),
                      (const Duration(minutes: 1), texts.lockMinute),
                      (const Duration(minutes: 5), texts.lockFive),
                    ])
                      _DelayRow(delay: delay, name: name),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              GroupedList(
                lineStart: GroupedList.settingLine,
                children: [
                  if (_hasBiometrics ?? false)
                    SwitchRow(
                      icon: AppIcon.fingerprint,
                      title: texts.useBiometrics,
                      details: texts.biometricsHint,
                      isOn: settings.useBiometrics,
                      onChanged: (use) => lock.change(
                        LockSettings(useBiometrics: use, delay: settings.delay),
                      ),
                    ),
                  SettingRow(
                    icon: AppIcon.pencil,
                    title: texts.changePin,
                    onTap: () => _choose(true),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              GroupedList(
                children: [
                  ListRow(
                    title: texts.turnOffLock,
                    minHeight: 50,
                    padding: const EdgeInsets.symmetric(horizontal: 17),
                    onTap: lock.remove,
                  ),
                ],
              ),
              const SizedBox(height: 14),
            ],
            if (settings == null)
              GroupedList(
                lineStart: GroupedList.settingLine,
                children: [
                  _Reason(icon: AppIcon.lock, text: texts.lockIntro),
                  if (_hasBiometrics ?? false)
                    _Reason(
                      icon: AppIcon.fingerprint,
                      text: texts.biometricsToo,
                    ),
                  if (note != null) _Reason(icon: AppIcon.undo, text: note),
                ],
              )
            else if (note != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Balanced(
                  child: Text(note, style: TextStyles.of(context).bodySoft),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Whether there is a lock, told by the lamp: a locked app is lit.
class _LockState extends StatelessWidget {
  const _LockState({required this.isOn});

  final bool isOn;

  static const _sign = 74.0;
  static const _gap = 24.0;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final details = isOn ? texts.lockIsOn : texts.lockIsOff;
    final sign = LampSign(height: _sign, light: isOn ? 1 : LampSign.off);
    final words = MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.4,
            child: Text(
              isOn ? texts.lockOn : texts.lockOff,
              style: styles.lockTitle,
            ),
          ),
          Balanced(child: Text(details, style: styles.label)),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 14, 22, 0),
      child: LayoutBuilder(
        builder: (context, box) =>
            namesFit(
              context,
              details,
              styles.label,
              width: box.maxWidth - _sign - _gap,
              lines: 4,
            )
            ? Row(
                spacing: _gap,
                children: [
                  sign,
                  Expanded(child: words),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [sign, words],
              ),
      ),
    );
  }
}

class _DelayRow extends StatelessWidget {
  const _DelayRow({required this.delay, required this.name});

  final Duration delay;
  final String name;

  @override
  Widget build(BuildContext context) => RadioListTile(
    value: delay,
    controlAffinity: ListTileControlAffinity.trailing,
    contentPadding: const EdgeInsetsDirectional.only(start: 17, end: 7),
    shape: RoundedRectangleBorder(borderRadius: GroupedList.cornersOf(context)),
    title: Text(name, style: TextStyles.of(context).settingTitle),
  );
}

/// What is worth knowing before a lock is set.
class _Reason extends StatelessWidget {
  const _Reason({required this.icon, required this.text});

  final AppIcon icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(15, 13, 17, 11),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        LineIcon(icon, size: 24, color: Palette.of(context).link),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Balanced(
              child: Text(text, style: TextStyles.of(context).body),
            ),
          ),
        ),
      ],
    ),
  );
}
