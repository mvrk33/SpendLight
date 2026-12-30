import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/lock_rules.dart';
import '../l10n/app_localizations.dart';
import 'buttons.dart';
import 'keypad.dart';
import 'lamp_page.dart';
import 'palette.dart';
import 'text_styles.dart';

/// Enters a PIN. [onEntered] runs once every digit is there, and the digits are
/// cleared afterwards.
class PinPad extends StatefulWidget {
  const PinPad({
    required this.onEntered,
    this.digits = longPin,
    this.message,
    this.spokenMessage,
    this.isEnabled = true,
    this.onTyped,
    this.onBiometrics,
    super.key,
  });

  final Future<void> Function(String pin) onEntered;

  /// How many the PIN has.
  final int digits;

  /// What went wrong, read out by screen readers.
  final String? message;

  /// Read out instead of a [message] that changes every second.
  final String? spokenMessage;
  final bool isEnabled;

  /// How many digits there are, after each change. The lamp of the lock grows
  /// brighter with them.
  final ValueChanged<int>? onTyped;

  /// Shows the key for a fingerprint or face.
  final VoidCallback? onBiometrics;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> with SingleTickerProviderStateMixin {
  late final _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );
  var _pin = '';
  var _isChecking = false;

  /// Whether typing has begun since [PinPad.message] was shown. It is gone
  /// then, so that the same one is read out again the next time.
  var _isTyping = false;

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  void _change(String pin) {
    setState(() => _pin = pin);
    widget.onTyped?.call(pin.length);
  }

  Future<void> _press(String key) async {
    if (key == '<') {
      if (_pin.isNotEmpty) _change(_pin.substring(0, _pin.length - 1));
      return;
    }
    HapticFeedback.selectionClick();
    _isTyping = true;
    _change(_pin + key);
    if (_pin.length < widget.digits) return;
    setState(() => _isChecking = true);
    try {
      await widget.onEntered(_pin);
    } finally {
      if (mounted) {
        _isChecking = false;
        _isTyping = false;
        _change('');
        // The message about it arrives with the next frame.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted &&
              widget.message != null &&
              !MediaQuery.disableAnimationsOf(context)) {
            _shake.forward(from: 0);
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final message = _isTyping ? null : widget.message;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          liveRegion: true,
          label: Texts.of(context).pinProgress(_pin.length, widget.digits),
          child: AnimatedBuilder(
            animation: _shake,
            // Three times to and fro, less each time.
            builder: (context, child) => Transform.translate(
              offset: Offset(
                math.sin(_shake.value * 6 * math.pi) * 8 * (1 - _shake.value),
                0,
              ),
              child: child,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 19,
              children: [
                for (var i = 0; i < widget.digits; i++)
                  _PinDot(isFilled: i < _pin.length),
              ],
            ),
          ),
        ),
        ConstrainedBox(
          // Room for two lines, so that no key moves away under a finger.
          constraints: const BoxConstraints(minHeight: 45),
          child: Center(
            heightFactor: 1,
            child: message == null
                ? null
                : Padding(
                    padding: const EdgeInsets.fromLTRB(16, 3, 16, 1),
                    child: Semantics(
                      liveRegion: true,
                      label: widget.spokenMessage,
                      excludeSemantics: widget.spokenMessage != null,
                      child: Text(
                        message,
                        textAlign: TextAlign.center,
                        style: TextStyles.of(context).body
                            .copyWith(color: Palette.of(context).over),
                      ),
                    ),
                  ),
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 332),
          child: Keypad(
            decimal: null,
            isForPin: true,
            onPress: widget.isEnabled && !_isChecking ? _press : null,
            onBiometrics: widget.onBiometrics,
          ),
        ),
      ],
    );
  }
}

/// One digit of the PIN. In the dark it lights up. The light theme has no warm
/// light on its pages, so there it is only filled.
class _PinDot extends StatelessWidget {
  const _PinDot({required this.isFilled});

  final bool isFilled;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final full = palette.ink;
    final empty = palette.quiet;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      width: 17,
      height: 17,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isFilled ? full : full.withValues(alpha: 0),
        border: Border.all(color: isFilled ? full : empty, width: 2),
      ),
    );
  }
}

/// Chooses a new PIN by entering it twice. Four digits, or six for those who want
/// them.
class ChoosePin extends StatefulWidget {
  const ChoosePin({
    required this.onChosen,
    this.onLight,
    this.isEasy = isEasyPin,
    super.key,
  });

  final Future<void> Function(String pin) onChosen;

  /// Which PINs are refused, because anybody would try them first.
  final bool Function(String pin) isEasy;

  /// How bright the lamp of the page should be with the digits there are.
  final ValueChanged<double>? onLight;

  @override
  State<ChoosePin> createState() => _ChoosePinState();
}

class _ChoosePinState extends State<ChoosePin> {
  var _digits = shortPin;
  String? _first;
  String? _message;

  Future<void> _entered(String pin) async {
    final texts = Texts.of(context);
    final first = _first;
    if (first == null) {
      setState(() {
        final isEasy = widget.isEasy(pin);
        _message = isEasy ? texts.pinEasy : null;
        _first = isEasy ? null : pin;
      });
      return;
    }
    if (first != pin) {
      setState(() {
        _first = null;
        _message = texts.pinsDiffer;
      });
      return;
    }
    try {
      await widget.onChosen(pin);
    } on Object {
      if (mounted) {
        setState(() {
          _first = null;
          _message = texts.saveFailed;
        });
      }
    }
  }

  void _change(int digits) {
    setState(() {
      _digits = digits;
      _first = null;
      _message = null;
    });
    widget.onLight?.call(LampSign.resting);
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final other = _digits == shortPin ? longPin : shortPin;
    final choice = LinkButton(
      texts.digitPin(other),
      onPressed: () => _change(other),
    );
    // Below the keys nobody would see it there.
    final isLow = MediaQuery.sizeOf(context).height < 480;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            _first == null ? texts.choosePin(_digits) : texts.repeatPin,
            textAlign: TextAlign.center,
            style: TextStyles.of(context).rowTitle,
          ),
        ),
        if (_first == null && isLow) choice else const SizedBox(height: 18),
        PinPad(
          // Without the digits of the other length.
          key: ValueKey(_digits),
          digits: _digits,
          onEntered: _entered,
          onTyped: (typed) =>
              widget.onLight?.call(LampSign.lightFor(typed, of: _digits)),
          message: _message,
        ),
        if (_first == null && !isLow) choice,
      ],
    );
  }
}
