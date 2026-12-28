import 'package:material_ui/material_ui.dart';

import 'app_page.dart';

/// A route shown as one card in the middle of the screen, over the page it
/// belongs to. A tap beside it closes it.
class CardPage extends Page<void> {
  const CardPage({required this.child, super.key});

  /// Fills the screen, and leaves free what is not the card.
  final Widget child;

  @override
  Route<void> createRoute(BuildContext context) => _CardRoute(
    page: this,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    calm: MediaQuery.disableAnimationsOf(context)
        ? calmController(Navigator.of(context))
        : null,
  );
}

class _CardRoute extends RawDialogRoute<void> {
  _CardRoute({
    required CardPage page,
    required String super.barrierLabel,
    this.calm,
  }) : super(
         settings: page,
         // As behind a sheet.
         barrierColor: const Color(0xB3060A16),
         transitionDuration: calm == null
             ? const Duration(milliseconds: 260)
             : calmFade,
         traversalEdgeBehavior: TraversalEdgeBehavior.closedLoop,
         pageBuilder: (_, _, _) => page.child,
         transitionBuilder: (_, animation, _, child) {
           final light = CurvedAnimation(
             parent: animation,
             curve: Curves.easeOutCubic,
             reverseCurve: Curves.easeInCubic,
           );
           final faded = FadeTransition(opacity: light, child: child);
           return calm != null
               ? faded
               : ScaleTransition(
                   scale: Tween(begin: 0.95, end: 1.0).animate(light),
                   child: faded,
                 );
         },
       );

  /// Fades also where the phone asks for less movement.
  final AnimationController? calm;

  @override
  AnimationController createAnimationController() =>
      calm ?? super.createAnimationController();
}
