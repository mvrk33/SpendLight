import 'package:material_ui/material_ui.dart';

/// Keeps a page from growing so wide that a name and its amount lie far apart,
/// as on a tablet.
class PageWidth extends StatelessWidget {
  const PageWidth({required this.child, super.key});

  static const _widest = 720.0;

  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Theme.of(context).scaffoldBackgroundColor,
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _widest),
        child: child,
      ),
    ),
  );
}
