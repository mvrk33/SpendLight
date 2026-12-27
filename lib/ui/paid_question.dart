import 'package:material_ui/material_ui.dart';

import '../domain/calendar.dart';
import '../l10n/app_localizations.dart';
import 'dates.dart';

/// Asks whether a bill was paid before the last balance check. If so, its money
/// was already missing then, and counting it now would count it twice.
///
/// Null when the question was closed without an answer.
Future<bool?> askPaidBeforeCheck(
  BuildContext context, {
  required String name,
  required Day checkDay,
}) => showDialog<bool>(
  context: context,
  builder: (context) {
    final texts = Texts.of(context);
    return AlertDialog(
      title: Text(texts.paidWhenTitle(name)),
      content: Text(texts.paidWhenBody(shortDate(context, checkDay))),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(texts.paidBefore),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(texts.paidAfter),
        ),
      ],
    );
  },
);
