import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../state/updates.dart';

/// Lets the large card about updates come by itself, in the one moment when it
/// is in nobody's way: right after the app was opened or unlocked, on the Month
/// page, and before anything was touched. The first touch, any other page and a
/// few seconds end that moment until the app is opened again.
class UpdateMoment extends ConsumerStatefulWidget {
  const UpdateMoment({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<UpdateMoment> createState() => _UpdateMomentState();
}

class _UpdateMomentState extends ConsumerState<UpdateMoment> {
  /// First the page is there, and whatever else the app was opened for.
  static const _wait = Duration(milliseconds: 700);
  static const _end = Duration(seconds: 5);

  late final AppLifecycleListener _lifecycle;
  Timer? _timer;
  var _isMoment = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onShow: _opened, onHide: _left);
    _opened();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _opened() {
    _timer?.cancel();
    _timer = Timer(_wait, () {
      setState(() => _isMoment = true);
      _timer = Timer(_end, _over);
    });
  }

  void _left() {
    _timer?.cancel();
    _isMoment = false;
  }

  void _over() {
    _timer?.cancel();
    _isMoment = false;
    ref.read(hasBegunProvider.notifier).set();
  }

  void _greet(UpdateGreeting greeting) {
    if (!mounted ||
        !_isMoment ||
        ref.read(updateGreetingProvider) != greeting) {
      return;
    }
    final router = GoRouter.of(context);
    final isAlone =
        router.state.matchedLocation == '/month' &&
        // Also no dialog, which the router knows nothing of.
        !Navigator.of(context, rootNavigator: true).canPop();
    _over();
    if (!isAlone) return;
    router.push(switch (greeting) {
      UpdateGreeting.offer => '/update',
      UpdateGreeting.welcome => '/updated',
    }).ignore();
  }

  @override
  Widget build(BuildContext context) {
    final greeting = ref.watch(updateGreetingProvider);
    if (_isMoment && greeting != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _greet(greeting));
    }
    return Listener(onPointerDown: (_) => _over(), child: widget.child);
  }
}
