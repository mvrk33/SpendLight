import 'package:material_ui/material_ui.dart';

import '../../ui/icons.dart';
import '../../ui/palette.dart';
import '../../ui/surfaces.dart';

enum PathState {
  /// Nothing goes this way yet.
  off,
  moving,
  done,

  /// It stopped, and waits for the user.
  stuck,
}

/// The way of a backup: from one place through a lock to another. What the
/// words beside it say, so a screen reader passes it by.
class BackupPath extends StatefulWidget {
  const BackupPath({
    this.from = AppIcon.phone,
    this.to = AppIcon.cloud,
    this.state = PathState.off,
    this.isLocked = true,
    super.key,
  });

  final AppIcon from;
  final AppIcon to;
  final PathState state;

  /// Whether what goes this way is encrypted.
  final bool isLocked;

  @override
  State<BackupPath> createState() => _BackupPathState();
}

class _BackupPathState extends State<BackupPath>
    with SingleTickerProviderStateMixin {
  late final _flow = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  void _follow() {
    final moves =
        widget.state == PathState.moving &&
        !MediaQuery.disableAnimationsOf(context);
    if (moves && !_flow.isAnimating) _flow.repeat();
    if (!moves) _flow.stop();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _follow();
  }

  @override
  void didUpdateWidget(BackupPath old) {
    super.didUpdateWidget(old);
    _follow();
  }

  @override
  void dispose() {
    _flow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final state = widget.state;
    final goes = state == PathState.moving || state == PathState.done;
    final color = goes ? palette.link : palette.quiet;
    return ExcludeSemantics(
      child: Center(
        child: SizedBox(
          width: 256,
          height: 62,
          child: Row(
            children: [
              _Place(widget.from, color: palette.ink),
              Expanded(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: _PathPainter(
                            _flow,
                            color: color,
                            isWhole: state == PathState.done,
                            isMirrored:
                                Directionality.of(context) == TextDirection.rtl,
                          ),
                        ),
                      ),
                    ),
                    if (widget.isLocked)
                      DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: palette.cardEnd,
                          border: Border.all(color: color, width: 1.5),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: LineIcon(
                            AppIcon.lock,
                            size: 20,
                            color: goes ? palette.ink : palette.muted,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              _Place(
                state == PathState.stuck && widget.to == AppIcon.cloud
                    ? AppIcon.cloudOff
                    : widget.to,
                color: goes ? palette.ink : palette.muted,
                isDone: state == PathState.done,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Place extends StatelessWidget {
  const _Place(this.icon, {required this.color, this.isDone = false});

  final AppIcon icon;
  final Color color;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return SizedBox.square(
      dimension: 62,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: palette.cardBox(radius: Radii.hero / 2),
              child: LineIcon(icon, size: 32, color: color),
            ),
          ),
          if (isDone)
            PositionedDirectional(
              end: -6,
              bottom: -6,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.check,
                  border: Border.all(color: palette.background, width: 2.5),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(5.5),
                  child: LineIcon(
                    AppIcon.check,
                    size: 14,
                    stroke: 3.2,
                    color: palette.onCheck,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PathPainter extends CustomPainter {
  _PathPainter(
    this.flow, {
    required this.color,
    required this.isWhole,
    required this.isMirrored,
  }) : super(repaint: flow);

  static const _step = 9.0;

  final Animation<double> flow;
  final Color color;
  final bool isWhole;
  final bool isMirrored;

  @override
  void paint(Canvas canvas, Size size) {
    if (isMirrored) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final y = size.height / 2;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.5;
    if (isWhole) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      return;
    }
    canvas.clipRect(Offset.zero & size);
    // One dot in the middle, below the lock, so that both halves are alike.
    final middle = size.width / 2;
    final reach = (middle / _step).floor();
    for (var i = -reach - 1; i <= reach; i++) {
      final x = middle + (i + flow.value) * _step;
      // They come and go at the ends instead of being cut.
      final room = (x < middle ? x : size.width - x) / _step;
      if (room <= 0.4) continue;
      canvas.drawCircle(
        Offset(x, y),
        1.7,
        paint
          ..color = color.withValues(alpha: color.a * (room - 0.4).clamp(0, 1)),
      );
    }
  }

  @override
  bool shouldRepaint(_PathPainter old) =>
      old.color != color ||
      old.isWhole != isWhole ||
      old.isMirrored != isMirrored;
}
