import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/security/app_lock.dart';
import '../../l10n/app_localizations.dart';
import '../../state/lock.dart';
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
  Timer? _ticker;
  Timer? _darkness;
  DateTime? _waitUntil;
  String? _message;

  /// The whole pause, said once instead of every second.
  String? _spokenWait;

  @override
  void initState() {
    super.initState();
    _loadWait();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _darkness?.cancel();
    super.dispose();
  }

  /// A pause goes on after closing and opening the app.
  Future<void> _loadWait() async {
    try {
      _startWait(await ref.read(appLockProvider).currentWait());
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
      _waitUntil = DateTime.now().add(wait);
      _spokenWait = _waitText(wait.inSeconds);
    });
    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (DateTime.now().isBefore(_waitUntil!)) {
        setState(() {});
        return;
      }
      timer.cancel();
      widget.onLight(LampSign.resting);
      setState(() {
        _waitUntil = null;
        _message = Texts.of(context).pinAgain;
      });
    });
  }

  String _waitText(int left) =>
      Texts.of(context)
          .pinWait('${left ~/ 60}:${(left % 60).toString().padLeft(2, '0')}');

  void _typed(int digits) {
    // The digits of a wrong PIN go by themselves, and the lamp stays off.
    if (digits == 0 && (_darkness?.isActive ?? false)) return;
    _darkness?.cancel();
    if (_waitUntil == null) widget.onLight(LampSign.lightFor(digits));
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
    final until = _waitUntil;
    var message = _message;
    if (until != null) {
      message = _waitText(until.difference(DateTime.now()).inSeconds + 1);
    }
    return PinPad(
      onEntered: _entered,
      onTyped: _typed,
      message: message,
      spokenMessage: until == null ? null : _spokenWait,
      isEnabled: until == null,
      onBiometrics: widget.onBiometrics,
    );
  }
}
