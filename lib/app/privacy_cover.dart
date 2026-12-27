import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../ui/lamp_page.dart';

/// Hides the app whenever something else is in front of it.
///
/// Phones keep showing the live app while the app switcher opens, so blocking
/// the saved picture alone is not enough. The cover is the room of the lock, so
/// nothing moves when the app turns out to be locked.
class PrivacyCover extends StatefulWidget {
  const PrivacyCover({required this.child, super.key});

  final Widget child;

  @override
  State<PrivacyCover> createState() => _PrivacyCoverState();
}

class _PrivacyCoverState extends State<PrivacyCover>
    with SingleTickerProviderStateMixin {
  /// There at once, and gone softly.
  late final _cover = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 160),
  );
  late final AppLifecycleListener _lifecycle;
  static const _device = MethodChannel('spendlight/device');

  var _isCovered = false;
  var _isSplit = false;

  Future<void> _askSplit() async {
    try {
      _isSplit = await _device.invokeMethod<bool>('isSplit') ?? false;
    } on MissingPluginException {
      // Only Android tells.
    }
  }

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        // Beside another app, it stays readable while the other one is used.
        final isCovered = switch (state) {
          AppLifecycleState.resumed => false,
          AppLifecycleState.inactive => !_isSplit,
          _ => true,
        };
        if (isCovered == _isCovered) return;
        setState(() => _isCovered = isCovered);
        if (isCovered) {
          _cover.value = 1;
        } else {
          _cover.reverse();
        }
      },
    );
    _device.setMethodCallHandler((call) async {
      if (call.method == 'split') _isSplit = call.arguments == true;
    });
    _askSplit();
  }

  @override
  void dispose() {
    _device.setMethodCallHandler(null);
    _lifecycle.dispose();
    _cover.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      // Kept as it is, so nothing being typed is lost.
      ExcludeSemantics(excluding: _isCovered, child: widget.child),
      AnimatedBuilder(
        animation: _cover,
        builder: (context, room) =>
            _cover.value == 0 ? const SizedBox.shrink() : room!,
        child: IgnorePointer(
          ignoring: !_isCovered,
          child: FadeTransition(
            opacity: _cover,
            child: const ExcludeSemantics(child: LampRoom()),
          ),
        ),
      ),
    ],
  );
}
