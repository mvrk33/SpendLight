import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'palette.dart';
import 'text_styles.dart';

/// The one line for an expense, such as "chai 20", in the app and in the small
/// sheet of the widget.
class LineField extends StatelessWidget {
  const LineField({
    required this.controller,
    required this.onChanged,
    required this.onDone,
    this.focus,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode? focus;
  final ValueChanged<String> onChanged;

  /// The large key of the keyboard.
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final palette = Palette.of(context);
    final styles = TextStyles.of(context);
    final style = styles.sized(styles.rowTitle, 21, line: 26);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: palette.link, width: 2),
    );
    return MergeSemantics(
      child: Semantics(
        label: texts.lineLabel,
        child: TextField(
          controller: controller,
          focusNode: focus,
          autofocus: true,
          onChanged: onChanged,
          onEditingComplete: onDone,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          // Keyboards learn from what is typed. Notes should stay private.
          enableSuggestions: false,
          autocorrect: false,
          enableIMEPersonalizedLearning: false,
          inputFormatters: [LengthLimitingTextInputFormatter(200)],
          cursorColor: palette.link,
          style: style,
          decoration: InputDecoration(
            constraints: const BoxConstraints(minHeight: 58),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 16,
            ),
            fillColor: palette.card,
            hintText: texts.lineExample,
            hintStyle: style.copyWith(
              color: palette.quiet,
              fontWeight: FontWeight.w400,
            ),
            border: border,
            enabledBorder: border,
            focusedBorder: border,
          ),
        ),
      ),
    );
  }
}
