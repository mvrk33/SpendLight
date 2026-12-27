import 'package:material_ui/material_ui.dart';

/// Asks whether something happened before the last balance check. If so, the
/// money was already counted then, and counting it now would count it twice.
///
/// Null when the question was closed without an answer.
Future<bool?> askBeforeCheck(
  BuildContext context, {
  required String title,
  required String body,
  required String before,
  required String after,
}) => showDialog<bool>(
  context: context,
  builder: (context) => AlertDialog(
    scrollable: true,
    title: Text(title),
    content: Text(body),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, true),
        child: Text(before),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: Text(after),
      ),
    ],
  ),
);
