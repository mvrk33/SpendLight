import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'icons.dart';
import 'money_format.dart';
import 'palette.dart';
import 'text_styles.dart';

/// A form field for an amount. Refuses unclear text instead of rounding it.
///
/// The currency sign stands beside the amount, and the marks between thousands
/// follow what is typed. Fill it in with [MoneyFormat.plain].
class AmountField extends StatelessWidget {
  const AmountField({
    required this.controller,
    required this.format,
    required this.label,
    this.spokenLabel,
    this.allowZero = true,
    this.allowNegative = false,
    this.autofocus = false,
    this.isOptional = false,
    this.isMain = false,
    this.isLarge = false,
    this.helper,
    this.icon,
    this.onChanged,
    this.scrollPadding = const EdgeInsets.all(20),
    super.key,
  });

  final TextEditingController controller;
  final MoneyFormat format;
  final String label;

  /// Read out in place of [label], where only the page around it says whose
  /// amount this is.
  final String? spokenLabel;
  final bool allowZero;

  /// For an overdrawn account.
  final bool allowNegative;
  final bool autofocus;

  /// Allows an empty field.
  final bool isOptional;

  /// Larger: the one amount a sheet is about.
  final bool isMain;

  /// For the one amount a page asks for: as large as an amount at the top of a
  /// page.
  final bool isLarge;
  final String? helper;
  final AppIcon? icon;
  final ValueChanged<String>? onChanged;

  /// What to keep clear of when the field scrolls into sight, such as buttons
  /// that stay at the bottom.
  final EdgeInsets scrollPadding;

  @override
  Widget build(BuildContext context) {
    _placeCursor(context);
    final styles = TextStyles.of(context);
    final style = isLarge
        ? _largeStyle(context)
        : isMain
        ? styles.rateMoney
        : styles.fieldMoney;
    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      scrollPadding: scrollPadding,
      style: style,
      onChanged: onChanged,
      keyboardType: TextInputType.numberWithOptions(
        decimal: format.exponent > 0,
        signed: allowNegative,
      ),
      inputFormatters: [
        LengthLimitingTextInputFormatter(20),
        AmountGrouping(format),
      ],
      decoration: _decoration(context, style),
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

  /// Puts the cursor behind an amount that is there already. When the field has
  /// to do that itself, it also shows the handle for moving it, which hangs over
  /// whatever stands below.
  void _placeCursor(BuildContext context) {
    bool isNeeded() =>
        !controller.selection.isValid && controller.text.isNotEmpty;
    if (!isNeeded()) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted || !isNeeded()) return;
      controller.selection = TextSelection.collapsed(
        offset: controller.text.length,
      );
    });
  }

  /// It is large already, so it grows less than other text.
  static TextStyle _largeStyle(BuildContext context) {
    final style = TextStyles.of(context).screenMoney;
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    return style.copyWith(fontSize: style.fontSize! * math.min(1, 1.3 / scale));
  }

  InputDecoration _decoration(BuildContext context, TextStyle style) {
    final palette = Palette.of(context);
    final quiet = style.copyWith(
      color: isLarge ? palette.quiet : palette.muted,
    );
    final sign = isLarge ? quiet.sign : quiet;
    final around = format.signAround;
    final decoration = InputDecoration(
      label: Text(
        label,
        semanticsLabel: spokenLabel,
        overflow: TextOverflow.ellipsis,
      ),
      errorMaxLines: 3,
      helperText: helper,
      prefixIcon: icon == null ? null : LineIcon(icon!),
      prefixText: around.before.isEmpty ? null : around.before,
      prefixStyle: sign,
      suffixText: around.after.isEmpty ? null : around.after,
      suffixStyle: sign,
    );
    if (!isLarge) return decoration;

    InputBorder line(Color color, double width) => UnderlineInputBorder(
      borderSide: BorderSide(color: color, width: width),
    );
    return decoration.copyWith(
      filled: false,
      contentPadding: const EdgeInsets.only(top: 4, bottom: 6),
      floatingLabelBehavior: FloatingLabelBehavior.always,
      hintText: format.plain(0),
      hintStyle: quiet,
      enabledBorder: line(palette.quiet, 1.5),
      focusedBorder: line(palette.link, 2),
      errorBorder: line(palette.over, 1.5),
      focusedErrorBorder: line(palette.over, 2),
    );
  }
}

/// Writes 60000 as 60,000 while it is typed. Whoever types a mark of their own
/// is left alone: it may stand for decimals, and must not become another amount.
/// The field then says what is unclear.
class AmountGrouping extends TextInputFormatter {
  const AmountGrouping(this.format);

  final MoneyFormat format;

  static final _digit = RegExp(r'\p{Nd}', unicode: true);

  int _marksIn(String text) => format.groupSeparator.allMatches(text).length;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue old,
    TextEditingValue next,
  ) {
    final before = _marksIn(old.text);
    if (_marksIn(next.text) > before) return next;
    if (before > 0 && format.withMarks(old.text) != old.text) return next;
    final text = format.withMarks(next.text);
    if (text == null) return next;

    // The cursor stays in front of the same digits, and before a mark, or
    // deleting would never get past it.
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
