import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'icons.dart';
import 'money_format.dart';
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
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    style: TextStyles.of(context).fieldMoney.copyWith(fontSize: 20),
    autofocus: autofocus,
    onChanged: onChanged,
    keyboardType: TextInputType.numberWithOptions(
      decimal: format.exponent > 0,
      signed: allowNegative,
    ),
    inputFormatters: [LengthLimitingTextInputFormatter(20)],
    decoration: InputDecoration(
      labelText: label,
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
