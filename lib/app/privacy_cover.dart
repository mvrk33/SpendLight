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
  var _isCovered = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) =>
          setState(() => _isCovered = state != AppLifecycleState.resumed),
    );
  }

  @override
  void dispose() {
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
