import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/palette.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';

/// What an expense was for. It looks like a button until it is typed in.
class NoteField extends StatelessWidget {
  const NoteField({required this.controller, required this.focus, super.key});

  final TextEditingController controller;
  final FocusNode focus;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final palette = Palette.of(context);
    final styles = TextStyles.of(context);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(Radii.field),
      borderSide: BorderSide.none,
    );
    return ListenableBuilder(
      listenable: Listenable.merge([controller, focus]),
      builder: (context, _) {
        final isOpen = focus.hasFocus;
        final note = controller.text;
        return Stack(
          alignment: Alignment.center,
          children: [
            MergeSemantics(
              child: Semantics(
                label: texts.note,
                child: TextField(
                  controller: controller,
                  focusNode: focus,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  // Keyboards learn from what is typed. Notes should stay
                  // private.
                  enableSuggestions: false,
                  autocorrect: false,
                  enableIMEPersonalizedLearning: false,
                  inputFormatters: [LengthLimitingTextInputFormatter(200)],
                  style: styles.smallButton.copyWith(
                    // While it is closed the words below are seen instead.
                    color: isOpen ? null : Colors.transparent,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    constraints: const BoxConstraints(minHeight: 48),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    fillColor: palette.field,
                    border: border,
                    enabledBorder: border,
                    focusedBorder: border.copyWith(
                      borderSide: BorderSide(color: palette.link, width: 2),
                    ),
                  ),
                ),
              ),
            ),
            if (!isOpen)
              IgnorePointer(
                child: ExcludeSemantics(
                  child: LayoutBuilder(
                    builder: (context, box) => Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(width: 9),
                        // A small phone keeps the room for the note itself.
                        if (note.isEmpty || box.maxWidth > 96) ...[
                          LineIcon(
                            AppIcon.pencil,
                            size: iconSizeBeside(context, 18),
                            color: note.isEmpty ? palette.muted : palette.ink,
                          ),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: Text(
                            note.isEmpty ? texts.note : note,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: note.isEmpty
                                ? styles.bodySoft
                                : styles.smallButton,
                          ),
                        ),
                        const SizedBox(width: 9),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
