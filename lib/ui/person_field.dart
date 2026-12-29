import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/debts.dart';
import '../l10n/app_localizations.dart';
import 'icons.dart';
import 'large_text.dart';
import 'field_label.dart';

/// The name of somebody, typed or picked from those who are known already. The
/// app never asks for the contacts of the phone.
class PersonField extends StatelessWidget {
  const PersonField({
    required this.controller,
    required this.label,
    required this.known,
    required this.onPicked,
    this.onAdd,
    this.onChanged,
    this.validator,
    this.autofocus = false,
    super.key,
  });

  static const longest = 40;
  static const _most = 6;

  final TextEditingController controller;
  final String label;

  /// Names to offer, the likeliest first.
  final List<String> known;
  final ValueChanged<String> onPicked;

  /// Shows a plus in the field, for when more than one name can be given.
  final VoidCallback? onAdd;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) {
        final typed = nameKey(value.text);
        final offered = [
          for (final name in known)
            if (nameKey(name) case final key
                when key != typed && key.contains(typed))
              name,
        ].take(_most);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            TextFormField(
              controller: controller,
              autofocus: autofocus,
              textCapitalization: TextCapitalization.words,
              textInputAction: onAdd == null
                  ? TextInputAction.next
                  : TextInputAction.done,
              // Keyboards learn from what is typed. Names should stay private.
              enableSuggestions: false,
              autocorrect: false,
              enableIMEPersonalizedLearning: false,
              inputFormatters: [LengthLimitingTextInputFormatter(longest)],
              onChanged: onChanged,
              // Keeps the keyboard for the next name.
              onEditingComplete: onAdd,
              autovalidateMode: AutovalidateMode.onUserInteractionIfError,
              validator: validator,
              decoration: InputDecoration(
                label: FieldLabel(label),
                helperText: known.isEmpty ? texts.debtNameHelper : null,
                helperMaxLines: 3,
                errorMaxLines: 3,
                suffixIcon: onAdd == null || typed.isEmpty
                    ? null
                    : IconButton(
                        onPressed: onAdd,
                        icon: const LineIcon(AppIcon.plus),
                        tooltip: texts.splitAdd,
                      ),
              ),
            ),
            if (offered.isNotEmpty)
              Wrap(
                spacing: 8,
                // Large ones are higher than what reacts to a finger.
                runSpacing: hasLargeText(context) ? 8 : 0,
                children: [
                  for (final name in offered)
                    ActionChip(
                      label: Text(name, overflow: TextOverflow.ellipsis),
                      onPressed: () => onPicked(name),
                    ),
                ],
              ),
          ],
        );
      },
    );
  }
}
