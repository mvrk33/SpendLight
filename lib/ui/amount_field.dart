import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'icons.dart';
import 'money_format.dart';
import 'palette.dart';
import 'text_styles.dart';

/// A form field for an amount. Refuses unclear text instead of rounding it.
class AmountField extends StatelessWidget {
  const AmountField({
    required this.controller,
    required this.format,
    required this.label,
    this.allowZero = true,
    this.allowNegative = false,
    this.autofocus = false,
    this.isOptional = false,
    this.helper,
    this.icon,
    this.hasSign = false,
    this.isMain = false,
    this.onChanged,
    super.key,
  });

  final TextEditingController controller;
  final MoneyFormat format;
  final String label;
  final bool allowZero;

  /// For an overdrawn account.
  final bool allowNegative;
  final bool autofocus;

  /// Allows an empty field.
  final bool isOptional;
  final String? helper;
  final AppIcon? icon;

  /// Shows the currency sign with the figures of an amount, so that [label] need
  /// not name the currency. The marks between thousands follow what is typed, so
  /// fill it in with `MoneyFormat.plain`.
  final bool hasSign;

  /// Larger, and with a sign: the one amount a sheet is about.
  final bool isMain;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final figures = isMain
        ? styles.rateMoney
        : hasSign
        ? styles.fieldMoney
        : null;
    final around = format.signAround;
    final quiet = figures?.copyWith(color: Palette.of(context).muted);
    return TextFormField(
      controller: controller,
      style: figures,
      autofocus: autofocus,
      onChanged: onChanged,
      keyboardType: TextInputType.numberWithOptions(
        decimal: format.exponent > 0,
        signed: allowNegative,
      ),
      inputFormatters: [
        LengthLimitingTextInputFormatter(20),
        if (figures != null) AmountGrouping(format),
      ],
      decoration: InputDecoration(
        labelText: label,
        prefixText: figures == null || around.before.isEmpty
            ? null
            : around.before,
        suffixText: figures == null || around.after.isEmpty
            ? null
            : around.after,
        prefixStyle: quiet,
        suffixStyle: quiet,
        errorMaxLines: 3,
        helperText: helper,
        prefixIcon: icon == null ? null : LineIcon(icon!),
      ),
      autovalidateMode: AutovalidateMode.onUserInteractionIfError,
      validator: (text) {
        if (isOptional && (text ?? '').trim().isEmpty) return null;
        final amount = format.parse(text ?? '');
        if (amount == null ||
            (!allowNegative && amount < 0) ||
            (!allowZero && amount == 0)) {
          return Texts.of(context).amountInvalid(format.plain(125000));
        }
        return null;
      },
    );
  }
}

/// Keeps the marks between thousands right while an amount is typed: 125000
/// becomes 1,25,000. What someone types a mark into is left as it is, because it
/// may be meant as a decimal. The field then says what is unclear.
class AmountGrouping extends TextInputFormatter {
  const AmountGrouping(this.format);

  final MoneyFormat format;

  /// More digits than any amount has.
  static const _most = 15;

  /// [text] with its marks, or null when it is not a plain amount.
  String? _grouped(String text) {
    final [whole, ...rest] = text
        .replaceAll(format.groupSeparator, '')
        .split(format.decimalSeparator);
    final digits = RegExp(r'^[0-9]*$');
    if (whole.isEmpty ||
        whole.length > _most ||
        rest.length > (format.exponent > 0 ? 1 : 0) ||
        !digits.hasMatch(whole) ||
        !rest.every(digits.hasMatch)) {
      return null;
    }
    return format.whileTyping([whole, ...rest].join('.'));
  }

  int _marks(String text) => format.groupSeparator.allMatches(text).length;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue old,
    TextEditingValue now,
  ) {
    if (now.text.isEmpty || now.text == old.text) return now;
    // Keyboards may write other digits than the region does.
    if (format.whileTyping('') != '0') return now;
    final isOurs = old.text.isEmpty || _grouped(old.text) == old.text;
    if (!isOurs || _marks(now.text) > _marks(old.text)) return now;
    final text = _grouped(now.text);
    if (text == null || text == now.text) return now;
    // As many digits stay behind the cursor as there were.
    final at = now.selection.extentOffset;
    var after = at < 0
        ? 0
        : now.text.substring(at).replaceAll(format.groupSeparator, '').length;
    var end = text.length;
    while (after > 0 && end > 0) {
      end--;
      if (text[end] != format.groupSeparator) after--;
    }
    // Before a mark and not behind it, or deleting would never get past it.
    if (end > 0 && text[end - 1] == format.groupSeparator) end--;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: end),
    );
  }
}
