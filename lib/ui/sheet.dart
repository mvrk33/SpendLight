import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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
        onPressed: () => Navigator.pop(context),
        icon: const Icon(Icons.close),
        tooltip: Texts.of(context).close,
      ),
    ],
  );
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
        persist: false,
        duration: const Duration(seconds: 6),
        action: SnackBarAction(label: texts.undo, onPressed: undo),
      ),
    );
}

class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: () => context.push('/settings'),
    icon: const Icon(Icons.settings_outlined),
    tooltip: Texts.of(context).settings,
  );
}
