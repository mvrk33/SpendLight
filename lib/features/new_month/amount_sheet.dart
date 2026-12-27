import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/amount_field.dart';
import '../../ui/buttons.dart';
import '../../ui/money_format.dart';
import '../../ui/sheet.dart';

/// Changes the amount of one bill in the plan. [onSave] is not called when the
/// sheet is closed without saving.
Future<void> showAmountSheet(
  BuildContext context, {
  required String name,
  required int amount,
  required MoneyFormat format,
  required ValueChanged<int> onSave,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  barrierColor: DialogTheme.of(context).barrierColor,
  sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
      ? AnimationStyle.noAnimation
      : null,
  builder: (context) => Padding(
    // Keeps the field above the keyboard.
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: _AmountSheet(
      name: name,
      amount: amount,
      format: format,
      onSave: onSave,
    ),
  ),
);

class _AmountSheet extends StatefulWidget {
  const _AmountSheet({
    required this.name,
    required this.amount,
    required this.format,
    required this.onSave,
  });

  final String name;
  final int amount;
  final MoneyFormat format;
  final ValueChanged<int> onSave;

  @override
  State<_AmountSheet> createState() => _AmountSheetState();
}

class _AmountSheetState extends State<_AmountSheet> {
  final _form = GlobalKey<FormState>();
  late final _text = _selected(widget.format.editable(widget.amount));

  /// Typing replaces the old amount.
  static TextEditingController _selected(String text) =>
      TextEditingController.fromValue(
        TextEditingValue(
          text: text,
          selection: TextSelection(baseOffset: 0, extentOffset: text.length),
        ),
      );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    widget.onSave(widget.format.parse(_text.text)!);
    closeSheet(context);
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return Form(
      key: _form,
      child: SheetBody(
        title: widget.name,
        button: MainButton(texts.save, onPressed: _save),
        children: [
          AmountField(
            controller: _text,
            format: widget.format,
            label: '${texts.amount} (${widget.format.currency})',
            autofocus: true,
          ),
        ],
      ),
    );
  }
}
