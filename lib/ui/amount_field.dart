import 'dart:math' as math;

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
    this.onChanged,
    this.isLarge = false,
    this.spokenLabel,
    this.hasMarks = false,
    this.scrollPadding = const EdgeInsets.all(20),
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

  /// For the one amount a page asks for: as large as an amount at the top of a
  /// page, with the currency sign in front of it.
  final bool isLarge;

  /// Read out in place of [label], where only the page around it says whose
  /// amount this is.
  final String? spokenLabel;

  /// Puts the marks between thousands in while typing.
  final bool hasMarks;

  /// What to keep clear of when the field scrolls into sight, such as buttons
  /// that stay at the bottom.
  final EdgeInsets scrollPadding;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    autofocus: autofocus,
    scrollPadding: scrollPadding,
    style: isLarge ? _largeStyle(context) : null,
    onChanged: onChanged,
    keyboardType: TextInputType.numberWithOptions(
      decimal: format.exponent > 0,
      signed: allowNegative,
    ),
    inputFormatters: [
      LengthLimitingTextInputFormatter(20),
      if (hasMarks) _Marks(format),
    ],
    decoration: isLarge
        ? _largeDecoration(context)
        : InputDecoration(
            label: _labelText,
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

  Widget get _labelText =>
      Text(label, semanticsLabel: spokenLabel, overflow: TextOverflow.ellipsis);

  /// It is large already, so it grows less than other text.
  static TextStyle _largeStyle(BuildContext context) {
    final style = TextStyles.of(context).screenMoney;
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    return style.copyWith(fontSize: style.fontSize! * math.min(1, 1.3 / scale));
  }

  InputDecoration _largeDecoration(BuildContext context) {
    final style = _largeStyle(context);
    final soft = style.copyWith(color: Palette.of(context).quiet);
    final sign = format.signAround;
    InputBorder line(Color color, double width) => UnderlineInputBorder(
      borderSide: BorderSide(color: color, width: width),
    );
    final palette = Palette.of(context);
    return InputDecoration(
      label: _labelText,
      errorMaxLines: 3,
      helperText: helper,
      filled: false,
      contentPadding: const EdgeInsets.only(top: 4, bottom: 6),
      floatingLabelBehavior: FloatingLabelBehavior.always,
      hintText: format.plain(0),
      hintStyle: soft,
      prefixText: sign.before.isEmpty ? null : sign.before,
      prefixStyle: soft.sign,
      suffixText: sign.after.isEmpty ? null : sign.after,
      suffixStyle: soft.sign,
      enabledBorder: line(palette.quiet, 1.5),
      focusedBorder: line(palette.link, 2),
      errorBorder: line(palette.over, 1.5),
      focusedErrorBorder: line(palette.over, 2),
    );
  }
}

/// Writes 60000 as 60,000 while it is typed. Whoever types a mark of their own
/// is left alone: it may stand for decimals, and must not become another amount.
class _Marks extends TextInputFormatter {
  _Marks(this.format);

  final MoneyFormat format;

  static final _digit = RegExp(r'\p{Nd}', unicode: true);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue old,
    TextEditingValue next,
  ) {
    int marksIn(String text) => format.groupSeparator.allMatches(text).length;
    final before = marksIn(old.text);
    if (marksIn(next.text) > before) return next;
    if (before > 0 && format.withMarks(old.text) != old.text) return next;
    final text = format.withMarks(next.text);
    if (text == null) return next;

    // The cursor stays in front of the same digits.
    final cursor = next.selection.extentOffset.clamp(0, next.text.length);
    var after = _digit.allMatches(next.text.substring(cursor)).length;
    var at = text.length;
    while (at > 0 &&
        (after > 0 || text.startsWith(format.groupSeparator, at - 1))) {
      at--;
      if (_digit.hasMatch(text[at])) after--;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: at),
    );
  }
}
