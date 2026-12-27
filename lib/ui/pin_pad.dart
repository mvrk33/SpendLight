import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/lock_rules.dart';
import '../l10n/app_localizations.dart';
import 'keypad.dart';
import 'palette.dart';

/// Enters a PIN. [onEntered] runs once every digit is there, and the digits are
/// cleared afterwards.
class PinPad extends StatefulWidget {
  const PinPad({
    required this.onEntered,
    this.message,
    this.spokenMessage,
    this.isEnabled = true,
    super.key,
  });

  final Future<void> Function(String pin) onEntered;

  /// What went wrong, read out by screen readers.
  final String? message;

  /// Read out instead of a [message] that changes every second.
  final String? spokenMessage;
  final bool isEnabled;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  var _pin = '';
  var _isChecking = false;

  /// Whether typing has begun since [PinPad.message] was shown. It is gone
  /// then, so that the same one is read out again the next time.
  var _isTyping = false;

  Future<void> _press(String key) async {
    if (key == '<') {
      if (_pin.isNotEmpty) {
        setState(() => _pin = _pin.substring(0, _pin.length - 1));
      }
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _pin += key;
      _isTyping = true;
    });
    if (_pin.length < pinLength) return;
    setState(() => _isChecking = true);
    try {
      await widget.onEntered(_pin);
    } finally {
      if (mounted) {
        setState(() {
          _pin = '';
          _isChecking = false;
          _isTyping = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final message = _isTyping ? null : widget.message;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          liveRegion: true,
          label: Texts.of(context).pinProgress(_pin.length, pinLength),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 16,
            children: [
              for (var i = 0; i < pinLength; i++)
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < _pin.length ? palette.ink : null,
                    border: Border.all(color: palette.ink, width: 1.5),
                  ),
                ),
            ],
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Center(
            child: message == null
                ? null
                : Semantics(
                    liveRegion: true,
                    label: widget.spokenMessage,
                    excludeSemantics: widget.spokenMessage != null,
                    child: Text(
                      message,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge!
                          .copyWith(color: palette.over),
                    ),
                  ),
          ),
        ),
        Keypad(
          decimal: null,
          onPress: widget.isEnabled && !_isChecking ? _press : null,
        ),
      ],
    );
  }
}

/// Chooses a new PIN by entering it twice.
class ChoosePin extends StatefulWidget {
  const ChoosePin({required this.onChosen, super.key});

  final Future<void> Function(String pin) onChosen;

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
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: 24),
        PinPad(onEntered: _entered, message: _message),
      ],
    );
  }
}
