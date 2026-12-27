import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/lock_rules.dart';
import '../l10n/app_localizations.dart';
import 'keypad.dart';
import 'lamp_colours.dart';
import 'palette.dart';
import 'surfaces.dart';
import 'text_styles.dart';

/// Enters a PIN. [onEntered] runs once every digit is there, and the digits are
/// cleared afterwards.
class PinPad extends StatefulWidget {
  const PinPad({
    required this.onEntered,
    this.message,
    this.spokenMessage,
    this.isEnabled = true,
    this.onTyped,
    this.onBiometrics,
    super.key,
  });

  final Future<void> Function(String pin) onEntered;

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
    if (_pin.length < pinLength) return;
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
          label: Texts.of(context).pinProgress(_pin.length, pinLength),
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
                for (var i = 0; i < pinLength; i++)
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
    final full = palette.isDark ? LockColours.filledDot : palette.ink;
    final empty = palette.isDark ? LockColours.emptyDot : palette.quiet;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      width: 17,
      height: 17,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isFilled ? full : full.withValues(alpha: 0),
        border: Border.all(color: isFilled ? full : empty, width: 2),
        boxShadow: [
          if (isFilled && palette.isDark)
            BoxShadow(
              color: LockColours.dotGlow,
              blurRadius: blurOf(16),
              spreadRadius: 3,
            ),
        ],
      ),
    );
  }
}

/// Chooses a new PIN by entering it twice.
class ChoosePin extends StatefulWidget {
  const ChoosePin({required this.onChosen, this.onTyped, super.key});

  final Future<void> Function(String pin) onChosen;

  /// See [PinPad.onTyped].
  final ValueChanged<int>? onTyped;

  @override
  State<ChoosePin> createState() => _ChoosePinState();
}

class _ChoosePinState extends State<ChoosePin> {
  String? _first;
  String? _message;

  Future<void> _entered(String pin) async {
    final texts = Texts.of(context);
    final first = _first;
    if (first == null) {
      setState(() {
        _message = isEasyPin(pin) ? texts.pinEasy : null;
        _first = isEasyPin(pin) ? null : pin;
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

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            _first == null ? texts.choosePin : texts.repeatPin,
            textAlign: TextAlign.center,
            style: TextStyles.of(context).rowTitle,
          ),
        ),
        const SizedBox(height: 18),
        PinPad(onEntered: _entered, onTyped: widget.onTyped, message: _message),
      ],
    );
  }
}
