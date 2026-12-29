import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/money.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/money_format.dart';
import '../../ui/field_label.dart';

/// 850 as 8.5, with the decimal sign of the phone.
String rateText(int rate, MoneyFormat format) {
  final digits = '${rate % 100}'.padLeft(2, '0');
  final decimals = digits.endsWith('0') ? digits[0] : digits;
  return rate % 100 == 0
      ? '${rate ~/ 100}'
      : '${rate ~/ 100}${format.decimalSeparator}$decimals';
}

/// Null when it is not a clear rate, or more than 100 percent.
int? parseRate(String text, MoneyFormat format) {
  final rate = parseMinor(
    text.replaceAll('%', ''),
    exponent: 2,
    decimalSeparator: format.decimalSeparator,
    groupSeparator: '',
  );
  return rate == null || rate < 0 || rate > 10000 ? null : rate;
}

/// The interest rate for a year.
class RateField extends StatelessWidget {
  const RateField({
    required this.controller,
    required this.format,
    required this.onChanged,
    super.key,
  });

  final TextEditingController controller;
  final MoneyFormat format;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return TextFormField(
      controller: controller,
      onChanged: onChanged,
      enableIMEPersonalizedLearning: false,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [LengthLimitingTextInputFormatter(7)],
      decoration: InputDecoration(
        label: FieldLabel(texts.loanRate),
        helperText: texts.loanRateHint,
        helperMaxLines: 3,
        errorMaxLines: 3,
        suffixText: '%',
      ),
      autovalidateMode: AutovalidateMode.onUserInteractionIfError,
      validator: (text) => parseRate(text ?? '', format) == null
          ? texts.loanRateInvalid(rateText(850, format))
          : null,
    );
  }
}
