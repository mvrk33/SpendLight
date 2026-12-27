import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/models.dart';
import '../l10n/app_localizations.dart';
import 'app_page.dart';
import 'icons.dart';
import 'palette.dart';
import 'surfaces.dart';
import 'text_styles.dart';

/// A route shown as a sheet from the bottom, so features can open each other
/// by path without importing each other.
class SheetPage extends Page<void> {
  const SheetPage({required this.child, this.isFull = false, super.key});

  final Widget child;

  /// Fills the whole screen, also behind the clock, and paints its own ground:
  /// a hero, and below it a [SheetPanel]. Without this a sheet is as high as
  /// its content.
  final bool isFull;

  @override
  Route<void> createRoute(BuildContext context) => _SheetRoute(
    page: this,
    palette: Palette.of(context),
    names: MaterialLocalizations.of(context),
    calm: MediaQuery.disableAnimationsOf(context)
        ? calmController(Navigator.of(context))
        : null,
  );

  Widget _build(BuildContext context) {
    // Keeps fields above the keyboard.
    final body = Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: child,
    );
    if (!isFull) return body;
    // A sheet normally begins below the clock and is not told how high it is.
    final screen = MediaQueryData.fromView(View.of(context));
    final here = MediaQuery.of(context);
    return MediaQuery(
      data: here.copyWith(
        padding: here.padding.copyWith(top: screen.padding.top),
        viewPadding: here.viewPadding.copyWith(top: screen.viewPadding.top),
      ),
      child: SizedBox.expand(child: body),
    );
  }
}

class _SheetRoute extends ModalBottomSheetRoute<void> {
  _SheetRoute({
    required SheetPage page,
    required Palette palette,
    required MaterialLocalizations names,
    AnimationController? calm,
  }) : _isCalm = calm != null,
       super(
         settings: page,
         isScrollControlled: true,
         useSafeArea: !page.isFull,
         elevation: 0,
         backgroundColor: page.isFull ? Colors.transparent : palette.surface,
         shape: page.isFull
             ? const RoundedRectangleBorder()
             : palette.sheetShape,
         modalBarrierColor: const Color(0xB3060A16),
         barrierLabel: names.scrimLabel,
         barrierOnTapHint: names.scrimOnTapHint(names.bottomSheetLabel),
         transitionAnimationController: calm,
         // In its place from the start, while it fades in.
         sheetAnimationStyle: calm == null
             ? null
             : const AnimationStyle(curve: Threshold(0)),
         builder: page._build,
       );

  final bool _isCalm;

  @override
  AnimationController createAnimationController() {
    final controller = super.createAnimationController();
    // Also the one for the fade, which nobody else keeps.
    willDisposeAnimationController = true;
    return controller;
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _isCalm ? FadeTransition(opacity: animation, child: child) : child;
}

/// The surface of a sheet that lies on a hero, as in adding an expense. It
/// goes down to the edge of the screen, so the content keeps clear of that.
class SheetPanel extends StatelessWidget {
  const SheetPanel({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: palette.sheetShape,
        shadows: palette.sheetShadow,
      ),
      child: Material(
        color: palette.surface,
        shape: palette.sheetShape,
        clipBehavior: Clip.antiAlias,
        child: Padding(padding: const EdgeInsets.only(top: 12), child: child),
      ),
    );
  }
}

/// The content of a usual sheet: the title stays at the top and the button at
/// the bottom, and what is between them scrolls.
class SheetBody extends StatelessWidget {
  const SheetBody({
    required this.title,
    required this.children,
    this.button,
    this.spacing = 12,
    super.key,
  });

  final String title;
  final List<Widget> children;

  /// The main button, always in reach.
  final Widget? button;
  final double spacing;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, size) {
      final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
      // In landscape above a keyboard there is only room for the field itself.
      // The title and the button then scroll with the rest.
      final isRoomy = size.maxHeight >= 300 * scale.clamp(1, 1.5);
      final end = math.max(22.0, MediaQuery.paddingOf(context).bottom);
      final top = Padding(
        padding: EdgeInsets.symmetric(horizontal: isRoomy ? 8 : 0),
        child: SheetTitle(title),
      );
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: isRoomy ? top : null,
          ),
          Flexible(
            child: _FadingEnd(
              isOn: isRoomy && button != null,
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  20,
                  isRoomy ? 8 : 0,
                  20,
                  isRoomy && button != null ? _FadingEnd.height : end,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!isRoomy) top,
                    Column(
                      // Found again wherever it stands. A field that is made
                      // anew loses the keyboard it has just opened.
                      key: const ValueKey('fields'),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: spacing,
                      children: children,
                    ),
                    if (!isRoomy && button != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: button,
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (isRoomy && button != null)
            Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, end),
              child: button,
            ),
        ],
      );
    },
  );
}

/// What scrolls fades out above the button instead of being cut off there.
class _FadingEnd extends StatelessWidget {
  const _FadingEnd({required this.isOn, required this.child});

  static const height = 16.0;

  final bool isOn;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final surface = Palette.of(context).surface;
    return Stack(
      children: [
        child,
        if (isOn)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: height,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [surface.withValues(alpha: 0), surface],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The title in the middle, and at the start the way out. It keeps its height
/// of 48, so give it 8 at the sides where nothing else sets them.
class SheetTitle extends StatelessWidget {
  const SheetTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(
        onPressed: () => closeSheet(context),
        icon: const LineIcon(AppIcon.close),
        color: Palette.of(context).ink,
        tooltip: Texts.of(context).close,
      ),
      Expanded(
        child: Semantics(
          header: true,
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyles.of(context).sheetTitle,
          ),
        ),
      ),
      // As wide as the button, so that the middle is the middle.
      const SizedBox(width: 48, height: 48),
    ],
  );
}

/// Closes the sheet or page [context] belongs to, once. A second call, or one
/// after the user has already gone back, must not close the page underneath.
void closeSheet(BuildContext context) {
  if (!context.mounted) return;
  final route = ModalRoute.of(context);
  if (route == null || !route.isCurrent) return;

  final navigator = Navigator.of(context)..pop();
  // Flutter lets taps through a sheet while it slides away, so the second half
  // of a double tap would press whatever is underneath.
  final shield = OverlayEntry(
    builder: (_) => const AbsorbPointer(child: SizedBox.expand()),
  );
  navigator.overlay!.insert(shield);
  route.completed.whenComplete(() {
    shield
      ..remove()
      ..dispose();
  });
}

/// Runs a save at most once at a time, closes the sheet when it worked, and
/// says so when it did not.
mixin SavesOnce<T extends StatefulWidget> on State<T> {
  var isSaving = false;
  String? _problem;

  Future<void> saveOnce(Future<void> Function() save) async {
    if (isSaving) return;
    setState(() {
      isSaving = true;
      _problem = null;
    });
    try {
      await save();
      // Still saving as far as this sheet is concerned, so that a tap while it
      // slides away does nothing.
      if (mounted) closeSheet(context);
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          isSaving = false;
          _problem =
              describeError(error) ??
              (error is NotEnoughInGoalException
                  ? Texts.of(context).goalNotEnough
                  : Texts.of(context).saveFailed);
        });
      }
    }
  }

  /// Says more than "could not be saved" when the reason is known.
  String? describeError(Object error) => null;

  Widget get saveError => _problem != null
      ? Semantics(
          liveRegion: true,
          child: Text(
            _problem!,
            style: Theme.of(context).textTheme.bodyLarge!
                .copyWith(color: Palette.of(context).over),
          ),
        )
      : const SizedBox.shrink();
}

/// A short message with Undo, shown on the page under a closing sheet.
void showUndo(
  ScaffoldMessengerState messenger,
  Texts texts,
  String message,
  Future<void> Function() undo,
) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        // Six seconds is too short to reach Undo with a screen reader.
        persist: MediaQuery.accessibleNavigationOf(messenger.context),
        showCloseIcon: MediaQuery.accessibleNavigationOf(messenger.context),
        duration: const Duration(seconds: 6),
        action: SnackBarAction(
          label: texts.undo,
          onPressed: () async {
            try {
              await undo();
            } on Object {
              // For example when the money has been spent meanwhile.
              messenger.showSnackBar(SnackBar(content: Text(texts.undoFailed)));
            }
          },
        ),
      ),
    );
}

/// On the pages of the bar. The same page opened from elsewhere has a back
/// button instead.
class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key});

  @override
  Widget build(BuildContext context) => ModalRoute.canPopOf(context) ?? false
      ? const SizedBox.shrink()
      : IconButton(
          onPressed: () => context.push('/settings'),
          icon: const LineIcon(AppIcon.gear),
          tooltip: Texts.of(context).settings,
        );
}
