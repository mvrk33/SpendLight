import 'package:material_ui/material_ui.dart';

/// Lets what scrolls fade away at its top and its end for as long as there is
/// more on that side. For any ground, also one that changes its colour.
class SoftEdges extends StatefulWidget {
  const SoftEdges({required this.child, this.length = 26, super.key});

  /// Scrolls up and down.
  final Widget child;
  final double length;

  @override
  State<SoftEdges> createState() => _SoftEdgesState();
}

class _SoftEdgesState extends State<SoftEdges> {
  var _above = false;
  var _below = false;

  bool _check(ScrollMetrics metrics, int depth) {
    // Something inside that scrolls by itself has edges of its own.
    if (depth != 0) return false;
    final above = metrics.extentBefore > 1;
    final below = metrics.extentAfter > 1;
    if (above != _above || below != _below) {
      setState(() {
        _above = above;
        _below = below;
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (moved) => _check(moved.metrics, moved.depth),
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (moved) => _check(moved.metrics, moved.depth),
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (place) {
              const solid = Color(0xFF000000);
              const clear = Color(0x00000000);
              final part = (widget.length / place.height).clamp(0.0, 0.5);
              return LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  _above ? clear : solid,
                  solid,
                  solid,
                  _below ? clear : solid,
                ],
                stops: [0, part, 1 - part, 1],
              ).createShader(Offset.zero & place.size);
            },
            child: widget.child,
          ),
        ),
      );
}
