import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/palette.dart';

/// Asks before something that cannot simply be tapped away. The button that
/// does it says the same as the title.
Future<bool> confirm(
  BuildContext context,
  String title,
  String body, {
  bool isDangerous = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(Texts.of(context).cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: isDangerous
                ? TextButton.styleFrom(
                    foregroundColor: Palette.of(context).over,
                  )
                : null,
            child: Text(title),
          ),
        ],
      ),
    ) ??
    false;
