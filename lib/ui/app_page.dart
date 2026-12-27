import 'package:material_ui/material_ui.dart';

/// How long everything takes that would move, for people who asked their phone
/// for less movement.
const calmFade = Duration(milliseconds: 120);

/// A controller for [calmFade]. Flutter shortens others to nothing when less
/// movement is asked for, but a fade is what takes the place of it.
AnimationController calmController(TickerProvider vsync) => AnimationController(
  vsync: vsync,
  duration: calmFade,
  animationBehavior: AnimationBehavior.preserve,
);

/// A page that comes and goes the way the phone does it, with its own gesture
/// for going back. With less movement it only fades.
class AppPage extends MaterialPage<void> {
  const AppPage({required super.child, super.key});

  @override
  Route<void> createRoute(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context)
      ? _FadingPageRoute(this)
      : super.createRoute(context);
}

class _FadingPageRoute extends PageRoute<void>
    with MaterialRouteTransitionMixin<void> {
  _FadingPageRoute(AppPage page) : super(settings: page);

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => calmFade;

  @override
  Duration get reverseTransitionDuration => calmFade;

  @override
  AnimationController createAnimationController() => calmController(navigator!);

  // The page below stays where it is.
  @override
  DelegatedTransitionBuilder? get delegatedTransition => null;

  @override
  Widget buildContent(BuildContext context) => (settings as AppPage).child;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => FadeTransition(opacity: animation, child: child);
}
