import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/models.dart';
import '../l10n/app_localizations.dart';
import 'app_page.dart';
import 'icons.dart';
import 'large_text.dart';
import 'palette.dart';
import 'surfaces.dart';
import 'text_styles.dart';

/// A route shown as a sheet from the bottom, so features can open each other
/// by path without importing each other.
class SheetPage extends Page<void> {
  const SheetPage({
    required this.child,
    this.isFull = false,
    this.isForm = false,
    super.key,
  });

  final Widget child;

  /// Fills the whole screen, also behind the clock, and paints its own ground:
  /// a hero, and below it a [SheetPanel]. Without this a sheet is as high as
  /// its content.
  final bool isFull;

  /// Something is typed in it. A thumb that slips must not throw that away, so it
  /// only closes with its buttons and the way back.
  final bool isForm;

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
      // The keyboard of the phone may have round corners, or be a moment late.
      // Then the sheet is seen behind it, and not the page below.
      child: ColoredBox(
        color: Palette.of(context).surface,
        child: SizedBox.expand(child: body),
      ),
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
       _isFull = page.isFull,
       super(
         settings: page,
         isScrollControlled: true,
         useSafeArea: !page.isFull,
         enableDrag: !page.isFull && !page.isForm,
         isDismissible: !page.isForm,
         elevation: 0,
         // Other sheets stay narrow on a tablet.
         constraints: page.isFull ? const BoxConstraints() : null,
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
  final bool _isFull;

  /// So that the page below is neither drawn nor kept up to date while nothing
  /// of it can be seen. It is there again as soon as this one begins to close.
  @override
  bool get opaque => _isFull;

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
        color: palette.surface,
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
    this.problem,
    this.spacing = 12,
    super.key,
  });

  final String title;
  final List<Widget> children;

  /// The main button, always in reach.
  final Widget? button;

  /// Why the button did not work, right above it. Further up it could be out of
  /// sight.
  final Widget? problem;
  final double spacing;

  Widget? get _end => button == null || problem == null
      ? button
      : Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [problem!, button!],
        );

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
                        child: _end,
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (isRoomy && button != null)
            Padding(padding: EdgeInsets.fromLTRB(20, 0, 20, end), child: _end),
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
  const SheetTitle(
    this.text, {
    this.actions = const [],
    this.isRound = false,
    super.key,
  });

  final String text;

  /// Buttons at the other end, each 48 wide.
  final List<Widget> actions;

  /// Puts the way out on a round white button, as at the top of a page.
  final bool isRound;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(
        onPressed: () => closeSheet(context),
        icon: isRound
            ? DecoratedBox(
                decoration: ShapeDecoration(
                  shape: const CircleBorder(),
                  color: Palette.of(context).card,
                  shadows: Palette.of(context).cardShadow,
                ),
                child: const SizedBox.square(
                  dimension: 40,
                  child: Center(child: LineIcon(AppIcon.close, size: 22)),
                ),
              )
            : const LineIcon(AppIcon.close),
        padding: isRound ? const EdgeInsets.all(4) : null,
        color: Palette.of(context).ink,
        tooltip: Texts.of(context).close,
      ),
      // Both sides are as wide, so that the middle is the middle.
      if (actions.length > 1) SizedBox(width: 48.0 * (actions.length - 1)),
      Expanded(
        child: Semantics(
          header: true,
          child: Text(
            text,
            textAlign: TextAlign.center,
            textScaler: scalerForWholeWords(
              context,
              text,
              TextStyles.of(context).sheetTitle,
              // Both sides hold as many buttons, and a sheet has edges.
              width:
                  MediaQuery.widthOf(context) -
                  2 * 48 * math.max(actions.length, 1) -
                  16,
              isOneLine: true,
            ),
            style: TextStyles.of(context).sheetTitle,
          ),
        ),
      ),
      if (actions.isEmpty) const SizedBox(width: 48, height: 48),
      for (final action in actions) SizedBox(width: 48, child: action),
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
  /// Only for tests: what is behind the short words that the user sees.
  @visibleForTesting
  static void Function(Object error, StackTrace stack)? onFailed;

  var isSaving = false;
  String? _problem;
  var _isAsking = false;

  /// Saves after [ask], unless its question was closed without an answer. A
  /// second tap does not ask once more.
  Future<void> askAndSave(
    Future<({bool go, int? at})> Function() ask,
    Future<void> Function(int? at) save,
  ) async {
    if (isSaving || _isAsking) return;
    _isAsking = true;
    try {
      final when = await ask();
      if (!when.go || !mounted) return;
      await saveOnce(() => save(when.at));
    } finally {
      _isAsking = false;
    }
  }

  /// With [stays] the page is there again afterwards, for the next change.
  Future<void> saveOnce(
    Future<void> Function() save, {
    bool stays = false,
  }) async {
    if (isSaving) return;
    setState(() {
      isSaving = true;
      _problem = null;
    });
    try {
      await save();
      if (stays) {
        if (mounted) setState(() => isSaving = false);
        return;
      }
      // Still saving as far as this sheet is concerned, so that a tap while it
      // slides away does nothing.
      if (mounted) closeSheet(context);
    } on Object catch (error, stack) {
      SavesOnce.onFailed?.call(error, stack);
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

  /// Null as long as nothing went wrong.
  Widget? get saveError => _problem == null
      ? null
      : Semantics(
          liveRegion: true,
          child: Text(
            _problem!,
            style: Theme.of(context).textTheme.bodyLarge!
                .copyWith(color: Palette.of(context).over),
          ),
        );
}

/// Whether everything in [form] can be saved. If not, the first field that is
/// wrong comes into sight. It may have been scrolled away while the button was
/// not.
bool isComplete(GlobalKey<FormState> form) {
  final wrong = form.currentState!.validateGranularly();
  if (wrong.isEmpty) return true;
  double top(FormFieldState<Object?> field) =>
      (field.context.findRenderObject()! as RenderBox)
          .localToGlobal(Offset.zero)
          .dy;
  // They come in the order in which they were made, not as they stand.
  final first = wrong.reduce((a, b) => top(b) < top(a) ? b : a);
  // Together with what it says, which makes it higher.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (first.mounted) Scrollable.ensureVisible(first.context, alignment: 0.5);
  });
  return false;
}

/// A smaller button in a message, on its own line below the words.
typedef OtherAnswer = ({String label, VoidCallback onPressed});

/// A short message with Undo, shown on the page under a closing sheet.
void showUndo(
  ScaffoldMessengerState messenger,
  Texts texts,
  String message,
  Future<void> Function() undo, {
  OtherAnswer? other,
}) => showOffer(
  messenger,
  message,
  label: texts.undo,
  onPressed: undo,
  // For example when the money has been spent meanwhile.
  failed: texts.undoFailed,
  isLong: other != null,
  other: other,
);

/// A message with one thing to do about it. [failed] is said when that did not
/// work. Messages that take longer to read stay for longer.
void showOffer(
  ScaffoldMessengerState messenger,
  String message, {
  required String label,
  required Future<void> Function() onPressed,
  required String failed,
  bool isLong = false,
  OtherAnswer? other,
}) {
  // Never too short to reach the button with a screen reader.
  final stays = MediaQuery.accessibleNavigationOf(messenger.context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: other == null
            ? Text(message)
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(message),
                  Builder(
                    builder: (context) => TextButton(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        padding: const EdgeInsetsDirectional.only(end: 12),
                        foregroundColor: Palette.of(context).hero.muted,
                      ),
                      onPressed: () {
                        messenger.hideCurrentSnackBar();
                        other.onPressed();
                      },
                      child: Text(other.label),
                    ),
                  ),
                ],
              ),
        persist: stays,
        showCloseIcon: stays,
        duration: Duration(seconds: isLong ? 8 : 6),
        action: SnackBarAction(
          label: label,
          onPressed: () async {
            try {
              await onPressed();
            } on Object {
              messenger.showSnackBar(SnackBar(content: Text(failed)));
            }
          },
        ),
      ),
    );
}

/// Says that something from Event Counter was saved, with the way back to it.
void showPlanned(ScaffoldMessengerState messenger, Texts texts, String name) =>
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(texts.linkPlanned(name)),
          action: SnackBarAction(
            label: texts.linkBack,
            // Android then shows the app from before.
            onPressed: () => SystemNavigator.pop().ignore(),
          ),
        ),
      );
