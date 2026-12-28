import 'package:material_ui/material_ui.dart';

import '../../ui/palette.dart';

/// Lets the end of what scrolls fade into the sheet for as long as more comes
/// after it, instead of cutting through a word or an icon.
class FadingEnd extends StatefulWidget {
  const FadingEnd({
    required this.child,
    this.axis = Axis.vertical,
    this.length = 18,
    super.key,
  });

  /// A scroll view along [axis].
  final Widget child;
  final Axis axis;
  final double length;

  @override
  State<FadingEnd> createState() => _FadingEndState();
}

class _FadingEndState extends State<FadingEnd> {
  var _hasMore = false;

  bool _check(ScrollMetrics metrics) {
    if (metrics.axis != widget.axis) return false;
    final hasMore = metrics.extentAfter > 1;
    if (hasMore != _hasMore) setState(() => _hasMore = hasMore);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final surface = Palette.of(context).background;
    final isVertical = widget.axis == Axis.vertical;
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (moved) => _check(moved.metrics),
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (moved) => _check(moved.metrics),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            widget.child,
            if (_hasMore)
              PositionedDirectional(
                start: isVertical ? 0 : null,
                top: isVertical ? null : 0,
                end: 0,
                bottom: 0,
                width: isVertical ? null : widget.length,
                height: isVertical ? widget.length : null,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: isVertical
                            ? Alignment.topCenter
                            : AlignmentDirectional.centerStart,
                        end: isVertical
                            ? Alignment.bottomCenter
                            : AlignmentDirectional.centerEnd,
                        colors: [surface.withValues(alpha: 0), surface],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
