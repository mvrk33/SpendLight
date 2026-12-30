import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/security/app_lock.dart';
import '../../domain/lock_rules.dart';
import '../../l10n/app_localizations.dart';
import '../../state/lock.dart';
import '../../ui/buttons.dart';
import '../../ui/icons.dart';
import '../../ui/lamp_page.dart';
import '../../ui/pin_pad.dart';

/// Checks the PIN, with the pause after too many wrong ones.
class CheckPin extends ConsumerStatefulWidget {
  const CheckPin({
    required this.check,
    required this.onLight,
    this.onBiometrics,
    super.key,
  });

  /// Runs the check. A right PIN is handled by whoever passes this in.
  final Future<PinResult> Function(String pin) check;

  /// How bright the lamp of the page should be from now on. A wrong PIN turns
  /// it off for a moment, and a pause for as long as it lasts.
  final ValueChanged<double> onLight;

  /// Shows the key for a fingerprint or face.
  final VoidCallback? onBiometrics;

  @override
  ConsumerState<CheckPin> createState() => _CheckPinState();
}

class _CheckPinState extends ConsumerState<CheckPin> {
  late final AppLifecycleListener _lifecycle;
  Timer? _ticker;
  Timer? _darkness;

  /// The pause, and how much of it is over. Not by the time of day, which can be
  /// set back.
  Duration? _wait;
  final _waited = Stopwatch();
  String? _message;

  /// The whole pause, said once instead of every second.
  String? _spokenWait;

  @override
  void initState() {
    super.initState();
    // The phone may have slept, and the watch with it.
    _lifecycle = AppLifecycleListener(onResume: _loadWait);
    _loadWait();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _ticker?.cancel();
    _darkness?.cancel();
    super.dispose();
  }

  /// A pause goes on after closing and opening the app.
  Future<void> _loadWait() async {
    try {
      final wait = await ref.read(appLockProvider).currentWait();
      wait > Duration.zero ? _startWait(wait) : _endWait();
    } on Object {
      // Reported when a PIN is entered.
    }
  }

  void _startWait(Duration wait) {
    if (!mounted || wait <= Duration.zero) return;
    _ticker?.cancel();
    _darkness?.cancel();
    widget.onLight(LampSign.off);
    setState(() {
      _wait = wait;
      _waited
        ..reset()
        ..start();
      _spokenWait = _waitText(wait.inSeconds);
    });
    _ticker = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _waited.elapsed < wait ? setState(() {}) : _endWait(),
    );
  }

  void _endWait() {
    if (!mounted || _wait == null) return;
    _ticker?.cancel();
    widget.onLight(LampSign.resting);
    setState(() {
      _wait = null;
      _message = Texts.of(context).pinAgain;
    });
  }

  String _waitText(int left) =>
      Texts.of(context)
          .pinWait('${left ~/ 60}:${(left % 60).toString().padLeft(2, '0')}');

  /// Those of the PIN there is.
  int get _digits => ref.read(lockProvider).value?.settings?.digits ?? longPin;

  void _typed(int digits) {
    // The digits of a wrong PIN go by themselves, and the lamp stays off.
    if (digits == 0 && (_darkness?.isActive ?? false)) return;
    _darkness?.cancel();
    if (_wait == null) widget.onLight(LampSign.lightFor(digits, of: _digits));
  }

  void _goDark() {
    widget.onLight(LampSign.off);
    _darkness?.cancel();
    _darkness = Timer(
      const Duration(milliseconds: 600),
      () => widget.onLight(LampSign.resting),
    );
  }

  Future<void> _entered(String pin) async {
    final texts = Texts.of(context);
    try {
      final result = await widget.check(pin);
      if (!mounted) return;
      switch (result) {
        case PinRight():
          break;
        case PinWrong(:final triesLeft, :final wait):
          _goDark();
          setState(
            () => _message = triesLeft > 0
                ? texts.twoSentences(
                    texts.pinWrong,
                    texts.pinTriesLeft(triesLeft),
                  )
                : texts.pinWrong,
          );
          _startWait(wait);
        case PinMustWait(:final wait):
          _startWait(wait);
      }
    } on Object {
      if (mounted) setState(() => _message = texts.lockBroken);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wait = _wait;
    var message = _message;
    if (wait != null) {
      message = _waitText((wait - _waited.elapsed).inSeconds + 1);
    }
    return PinPad(
      digits: _digits,
      onEntered: _entered,
      onTyped: _typed,
      message: message,
      spokenMessage: wait == null ? null : _spokenWait,
      isEnabled: wait == null,
      onBiometrics: widget.onBiometrics,
    );
  }
}

/// Asks for the finger or face first where they are used, with the PIN one tap
/// away. The keys come by themselves once [showsPin], such as after the phone did
/// not know the finger.
class FingerOrPin extends StatelessWidget {
  const FingerOrPin({
    required this.showsPin,
    required this.onFinger,
    required this.onPin,
    required this.pin,
    super.key,
  });

  final bool showsPin;
  final VoidCallback onFinger;
  final VoidCallback onPin;

  /// The keys.
  final Widget pin;

  @override
  Widget build(BuildContext context) {
    if (showsPin) return pin;
    final texts = Texts.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 22,
      children: [
        Semantics(
          button: true,
          label: texts.useBiometrics,
          child: Material(
            color: Colors.white.withValues(alpha: 0.14),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onFinger,
              child: const SizedBox.square(
                dimension: 132,
                child: Center(
                  child: LineIcon(
                    AppIcon.fingerprint,
                    size: 68,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
        LinkButton(texts.enterPin, onPressed: onPin),
      ],
    );
  }
}
