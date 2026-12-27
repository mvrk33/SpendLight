import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/models.dart';
import '../l10n/app_localizations.dart';
import 'palette.dart';

/// A route shown as a sheet from the bottom, so features can open each other
/// by path without importing each other.
class SheetPage extends Page<void> {
  const SheetPage({required this.child, super.key});

  final Widget child;

  @override
  Route<void> createRoute(BuildContext context) => ModalBottomSheetRoute<void>(
    settings: this,
    isScrollControlled: true,
    useSafeArea: true,
    elevation: 0,
    backgroundColor: Palette.of(context).surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) => Padding(
      // Keeps fields above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: child,
    ),
  );
}

class SheetTitle extends StatelessWidget {
  const SheetTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(text, style: Theme.of(context).textTheme.titleMedium),
        ),
      ),
      IconButton(
        onPressed: () => closeSheet(context),
        icon: const Icon(Icons.close),
        tooltip: Texts.of(context).close,
      ),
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
        behavior: SnackBarBehavior.floating,
        elevation: 0,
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
          icon: const Icon(Icons.settings_outlined),
          tooltip: Texts.of(context).settings,
        );
}
