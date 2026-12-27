import 'package:material_ui/material_ui.dart';

import '../ui/app_page.dart';
import '../ui/lamp_page.dart';

/// Keeps the dark room in front until there is something to show, and then lets
/// its light open into the first page. So nothing flashes when the app starts,
/// and the right PIN leads straight from the lamp of the lock to the month.
class OpeningLight extends StatefulWidget {
  const OpeningLight({
    required this.isReady,
    required this.isInRoom,
    required this.child,
    super.key,
  });

  /// Whether [child] can be shown.
  final bool isReady;

  /// Whether [child] stands in the same room with a sign of its own, as the lock
  /// and the welcome do.
  final bool isInRoom;

  final Widget child;

  @override
  State<OpeningLight> createState() => _OpeningLightState();
}

class _OpeningLightState extends State<OpeningLight>
    with TickerProviderStateMixin {
  late final AnimationController _calm;
  late final AnimationController _light;
  AnimationController? _running;

  /// Whether the sign was in sight before. It is not there when the app starts
  /// without a lock, where it would only flash.
  late var _hasSign = widget.isInRoom;
  late var _isOver = widget.isReady;

  @override
  void initState() {
    super.initState();
    _calm = calmController(this);
    _light = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  @override
  void didUpdateWidget(OpeningLight old) {
    super.didUpdateWidget(old);
    if (widget.isInRoom) {
      _hasSign = true;
      _isOver = true;
      _stop();
    } else if (!widget.isReady) {
      _isOver = false;
      _stop();
    } else if (!old.isReady || old.isInRoom) {
      _open();
    }
  }

  /// The app can be locked again before the light has gone.
  void _stop() {
    _running?.value = 0;
    _running = null;
  }

  void _open() {
    final isCalm = MediaQuery.disableAnimationsOf(context);
    final running = _running = (isCalm ? _calm : _light)..value = 0;
    _isOver = false;
    running.forward().whenCompleteOrCancel(() {
      if (mounted && running.isCompleted) {
        setState(() {
          _isOver = true;
          _hasSign = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _calm.dispose();
    _light.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      widget.child,
      if (!_isOver)
        IgnorePointer(
          // Whoever is quick can already press what is behind it.
          ignoring: widget.isReady,
          child: ExcludeSemantics(child: _room(context)),
        ),
    ],
  );

  Widget _room(BuildContext context) {
    final running = _running;
    Animation<double> leaving(Animation<double> by, Curve curve) =>
        ReverseAnimation(by.drive(CurveTween(curve: curve)));
    final isWalking = _hasSign && running == _light;
    final room = LampRoom(
      light: LampSign.full,
      // Gone before the words of the page can be read through it.
      sign: !_hasSign
          ? const AlwaysStoppedAnimation(0)
          : isWalking
          ? leaving(_light, const Interval(0, 0.55, curve: Curves.easeOut))
          : const AlwaysStoppedAnimation(1),
    );
    if (running == null) return room;
    final faded = FadeTransition(
      opacity: leaving(
        running,
        isWalking
            ? const Interval(0.2, 1, curve: Curves.easeOut)
            : Curves.easeOutCubic,
      ),
      child: room,
    );
    if (!isWalking) return faded;
    // Towards the lamp, as if walking through its light.
    final sign = LampPlace.of(context).sign.center;
    final size = MediaQuery.sizeOf(context);
    return ScaleTransition(
      alignment: Alignment(
        sign.dx / size.width * 2 - 1,
        sign.dy / size.height * 2 - 1,
      ),
      scale: Tween<double>(
        begin: 1,
        end: 1.6,
      ).chain(CurveTween(curve: Curves.easeIn)).animate(running),
      child: faded,
    );
  }
}
