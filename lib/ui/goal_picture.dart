import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../domain/goal_plan.dart';
import 'goal_art.dart';
import 'money_format.dart';
import 'palette.dart';

/// The part of a goal that is there, from 0 to 1. Nothing while amounts are
/// hidden, because a picture would give them away.
double goalPart(int saved, int target, MoneyFormat format) =>
    format.isHidden || target <= 0 ? 0 : (saved / target).clamp(0, 1);

/// The small round picture of a goal. The name always stands next to it, so
/// screen readers skip it.
class GoalPicture extends StatelessWidget {
  const GoalPicture({required this.art, this.size = artSize, super.key});

  final GoalArt art;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _PicturePainter(art));
}

class _PicturePainter extends CustomPainter {
  const _PicturePainter(this.art);

  final GoalArt art;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..clipPath(Path()..addOval(Offset.zero & size))
      ..scale(size.width / artSize);
    paintArt(canvas, art);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PicturePainter old) => old.art != art;
}

/// How far a goal is, as a ring around its picture. The amounts stand next to
/// it in words.
class GoalRing extends StatelessWidget {
  const GoalRing({
    required this.art,
    required this.saved,
    required this.target,
    required this.format,
    super.key,
  });

  static const size = 56.0;

  final GoalArt art;
  final int saved;
  final int target;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context) => _Ring(
    art: art,
    part: goalPart(saved, target, format),
    colour: Palette.of(context).saving,
  );
}

class _Ring extends StatelessWidget {
  const _Ring({required this.art, required this.part, required this.colour});

  final GoalArt art;
  final double part;
  final Color colour;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _RingPainter(
      part: part,
      colour: colour,
      track: Palette.of(context).track,
    ),
    child: SizedBox.square(
      dimension: GoalRing.size,
      child: Center(child: GoalPicture(art: art)),
    ),
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.part,
    required this.colour,
    required this.track,
  });

  final double part;
  final Color colour;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final circle = (Offset.zero & size).deflate(2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawOval(circle, paint..color = track);
    if (part <= 0) return;
    canvas.drawArc(
      circle,
      -math.pi / 2,
      math.pi * 2 * part,
      false,
      paint..color = colour,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.part != part || old.colour != colour || old.track != track;
}

/// The line that brings the money from one goal to the next.
enum GoalLink {
  none,
  full,

  /// The money runs short before the goal it leads to.
  dotted;

  /// The line that leads to the goal with this [share]. A goal that is not in
  /// the plan, such as a paused one, has none.
  static GoalLink to(GoalShare? share) => share == null
      ? none
      : share.isShort
      ? dotted
      : full;
}

/// One goal in the list of all goals: its ring, joined to the goals above and
/// below, and [child] with everything there is to say about it. Rows have to
/// touch each other, or the line has holes.
class GoalStop extends StatefulWidget {
  const GoalStop({
    required this.art,
    required this.saved,
    required this.target,
    required this.format,
    required this.child,
    this.above = GoalLink.none,
    this.below = GoalLink.none,
    this.place = 0,
    super.key,
  });

  final GoalArt art;
  final int saved;
  final int target;
  final MoneyFormat format;
  final Widget child;

  /// From the goal before this one, so the same as its [below].
  final GoalLink above;
  final GoalLink below;

  /// Where it is in the list, from 0. When money is set aside for several goals
  /// they light up one after the other.
  final int place;

  @override
  State<GoalStop> createState() => _GoalStopState();
}

class _GoalStopState extends State<GoalStop>
    with SingleTickerProviderStateMixin {
  late final _move = AnimationController(vsync: this, value: 1);
  late double _to = _partOf(widget);
  late double _from = _to;
  double _start = 0;

  static double _partOf(GoalStop stop) =>
      goalPart(stop.saved, stop.target, stop.format);

  /// From 0 to 1 once it is the turn of this goal.
  double get _time => Interval(_start, 1).transform(_move.value);

  double get _part =>
      _from + (_to - _from) * Curves.easeOutCubic.transform(_time);

  @override
  void didUpdateWidget(GoalStop old) {
    super.didUpdateWidget(old);
    final part = _partOf(widget);
    if (part == _to) return;
    _from = _part;
    _to = part;
    // Showing hidden amounts again must not look like money being set aside.
    if (MediaQuery.disableAnimationsOf(context) ||
        widget.format.isHidden != old.format.isHidden) {
      _from = part;
      _move.value = 1;
      return;
    }
    final wait = part > _from ? 120 * widget.place : 0;
    _start = wait / (wait + 500);
    _move
      ..duration = Duration(milliseconds: wait + 500)
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return AnimatedBuilder(
      animation: _move,
      builder: (context, child) {
        final time = _time;
        final colour = _to > _from && time > 0
            ? Color.lerp(palette.savingInk, palette.saving, time)!
            : palette.saving;
        return CustomPaint(
          painter: _LinkPainter(
            above: widget.above,
            below: widget.below,
            colour: colour,
            isRightToLeft: Directionality.of(context) == TextDirection.rtl,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 67),
            child: Row(
              children: [
                _Ring(art: widget.art, part: _part, colour: colour),
                const SizedBox(width: 12),
                Expanded(child: child!),
              ],
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}

class _LinkPainter extends CustomPainter {
  const _LinkPainter({
    required this.above,
    required this.below,
    required this.colour,
    required this.isRightToLeft,
  });

  final GoalLink above;
  final GoalLink below;
  final Color colour;
  final bool isRightToLeft;

  static const _width = 2.5;

  @override
  void paint(Canvas canvas, Size size) {
    const radius = GoalRing.size / 2;
    final x = isRightToLeft ? size.width - radius : radius;
    final paint = Paint()..color = colour;

    void draw(GoalLink link, double top, double bottom) {
      if (link == GoalLink.none) return;
      final length = link == GoalLink.full ? bottom - top : _width;
      for (var y = top; y < bottom - 0.5; y += length + _width) {
        canvas.drawRect(
          Rect.fromLTRB(
            x - _width / 2,
            y,
            x + _width / 2,
            math.min(y + length, bottom),
          ),
          paint,
        );
      }
    }

    draw(above, 0, size.height / 2 - radius);
    draw(below, size.height / 2 + radius, size.height);
  }

  @override
  bool shouldRepaint(_LinkPainter old) =>
      old.above != above ||
      old.below != below ||
      old.colour != colour ||
      old.isRightToLeft != isRightToLeft;
}
