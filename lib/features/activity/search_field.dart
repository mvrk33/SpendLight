import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/charts/chart_parts.dart' show Lettering;
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/palette.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';

typedef OftenSearched = ({String key, String label});

/// Where a search is typed.
class SearchField extends StatelessWidget {
  const SearchField({
    required this.controller,
    required this.focus,
    required this.opensKeyboard,
    required this.onTyped,
    required this.onDone,
    required this.onClear,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focus;
  final bool opensKeyboard;
  final ValueChanged<String> onTyped;
  final ValueChanged<String> onDone;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final palette = Palette.of(context);
    const edge = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(Radii.field)),
      borderSide: BorderSide.none,
    );
    final hintWidth = Lettering.of(context)
        .widthOf(texts.searchHint, TextStyles.of(context).label);
    return LayoutBuilder(
      builder: (context, size) => ValueListenableBuilder(
        valueListenable: controller,
        builder: (context, value, _) => Stack(
          children: [
            // The hint names it only while it is empty.
            MergeSemantics(
              child: Semantics(
                label: value.text.isEmpty ? null : texts.search,
                child: TextField(
                  controller: controller,
                  focusNode: focus,
                  autofocus: opensKeyboard,
                  // The same words as in the notes, and just as private.
                  enableSuggestions: false,
                  autocorrect: false,
                  enableIMEPersonalizedLearning: false,
                  // More would only fill the page when nothing is found.
                  inputFormatters: [LengthLimitingTextInputFormatter(60)],
                  textInputAction: TextInputAction.search,
                  onChanged: onTyped,
                  onSubmitted: onDone,
                  decoration: InputDecoration(
                    // The whole hint or one word, but never half a hint.
                    hintText: hintWidth <= size.maxWidth - 62
                        ? texts.searchHint
                        : texts.search,
                    hintMaxLines: 1,
                    prefixIcon: const Padding(
                      padding: EdgeInsetsDirectional.only(start: 16, end: 6),
                      child: LineIcon(AppIcon.search, size: 22),
                    ),
                    prefixIconConstraints: const BoxConstraints(minHeight: 52),
                    contentPadding: EdgeInsetsDirectional.fromSTEB(
                      0,
                      14,
                      value.text.isEmpty ? 16 : 50,
                      14,
                    ),
                    border: edge,
                    enabledBorder: edge,
                    focusedBorder: edge.copyWith(
                      borderSide: BorderSide(color: palette.link, width: 2),
                    ),
                  ),
                ),
              ),
            ),
            if (value.text.isNotEmpty)
              PositionedDirectional(
                end: 2,
                top: 0,
                bottom: 0,
                child: Center(
                  child: IconButton(
                    onPressed: onClear,
                    icon: const LineIcon(AppIcon.close, size: 20),
                    color: palette.muted,
                    tooltip: texts.searchClear,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Notes that were used often, to search for with one tap.
class OftenChips extends StatelessWidget {
  const OftenChips({required this.often, required this.onChosen, super.key});

  final List<OftenSearched> often;
  final ValueChanged<OftenSearched> onChosen;

  @override
  Widget build(BuildContext context) {
    final chips = [
      Padding(
        padding: const EdgeInsetsDirectional.only(start: 2, end: 2),
        child: Text(
          Texts.of(context).searchOften,
          style: TextStyles.of(context).rowDetail,
        ),
      ),
      for (final note in often)
        ActionChip(
          label: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 180),
            child: Text(note.label, overflow: TextOverflow.ellipsis),
          ),
          onPressed: () => onChosen(note),
        ),
    ];
    if (hasLargeText(context)) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: chips,
        ),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(spacing: 8, children: chips),
    );
  }
}
