import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Hides the app whenever something else is in front of it.
///
/// Phones keep showing the live app while the app switcher opens, so blocking
/// the saved picture alone is not enough.
class PrivacyCover extends StatefulWidget {
  const PrivacyCover({required this.child, super.key});

  final Widget child;

  @override
  State<PrivacyCover> createState() => _PrivacyCoverState();
}

class _PrivacyCoverState extends State<PrivacyCover> {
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
      onStateChange: (state) => setState(() {
        // Beside another app, it stays readable while the other one is used.
        _isCovered = switch (state) {
          AppLifecycleState.resumed => false,
          AppLifecycleState.inactive => !_isSplit,
          _ => true,
        };
      }),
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      // Kept as it is, so nothing being typed is lost.
      ExcludeSemantics(excluding: _isCovered, child: widget.child),
      if (_isCovered)
        ColoredBox(color: Theme.of(context).scaffoldBackgroundColor),
    ],
  );
}
