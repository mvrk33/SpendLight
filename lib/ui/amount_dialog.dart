import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'amount_field.dart';
import 'money_format.dart';

/// Asks for one amount of a list. Null when it was closed without an answer, and
/// zero when the field was emptied.
Future<int?> askAmount(
  BuildContext context, {
  required String title,
  required int amount,
  required MoneyFormat format,
}) => showDialog<int>(
  context: context,
  builder: (context) =>
      _AmountDialog(title: title, amount: amount, format: format),
);

class _AmountDialog extends StatefulWidget {
  const _AmountDialog({
    required this.title,
    required this.amount,
    required this.format,
  });

  final String title;
  final int amount;
  final MoneyFormat format;

  @override
  State<_AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends State<_AmountDialog> {
  final _form = GlobalKey<FormState>();

  /// As hidden as on the page behind, for nobody typed it.
  late final _amount = TextEditingController(
    text: widget.amount == 0 || widget.format.isHidden
        ? ''
        : widget.format.plain(widget.amount),
  );

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final text = _amount.text.trim();
    Navigator.pop(context, text.isEmpty ? 0 : widget.format.parse(text));
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(widget.title),
      content: Form(
        key: _form,
        child: AmountField(
          controller: _amount,
          format: widget.format,
          label: texts.amount,
          autofocus: true,
          // An amount that cannot be seen is not taken away by mistake.
          isOptional: !widget.format.isHidden,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(texts.cancel),
        ),
        TextButton(onPressed: _save, child: Text(texts.save)),
      ],
    );
  }
}
