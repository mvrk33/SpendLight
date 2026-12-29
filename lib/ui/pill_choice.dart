import 'package:material_ui/material_ui.dart';

import 'large_text.dart';
import 'money_tint.dart';
import 'palette.dart';
import 'surfaces.dart';
import 'text_styles.dart';

/// One of a few short answers, all to be seen at once. Large or long words
/// stand below each other.
class PillChoice<T> extends StatelessWidget {
  const PillChoice({
    required this.choices,
    required this.chosen,
    required this.onChanged,
    this.tintOf,
    super.key,
  });

  final List<(T, String)> choices;
  final T chosen;
  final ValueChanged<T> onChanged;

  /// For what has a colour of its own, such as need and want. It is then not
  /// filled in the accent, which could look like the colour of the other one.
  final MoneyTint Function(T value)? tintOf;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => _build(
      context,
      isBelow: !shareLine(
        context,
        [for (final (_, name) in choices) name],
        TextStyles.of(context).smallButton,
        width: box.maxWidth - 10,
        around: 13,
      ),
    ),
  );

  Widget _build(BuildContext context, {required bool isBelow}) {
    final parts = [
      for (final (value, name) in choices)
        _Part(
          name: name,
          isChosen: value == chosen,
          tint: tintOf?.call(value),
          onTap: () => onChanged(value),
        ),
    ];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Material(
        color: Palette.of(context).field,
        borderRadius: BorderRadius.circular(Radii.field),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 5,
            vertical: isBelow ? 5 : 0,
          ),
          child: isBelow
              ? Column(children: parts)
              : Row(
                  children: [for (final part in parts) Expanded(child: part)],
                ),
        ),
      ),
    );
  }
}

class _Part extends StatelessWidget {
  const _Part({
    required this.name,
    required this.isChosen,
    required this.tint,
    required this.onTap,
  });

  final String name;
  final bool isChosen;
  final MoneyTint? tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final fill = tint?.tile(palette) ?? palette.chosen;
    final edge = tint?.shape(palette) ?? palette.chosen;
    final ink = tint?.ink(palette) ?? palette.onChosen;
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: isChosen,
        inMutuallyExclusiveGroup: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Radii.button),
          // The chosen one is 38 high, and 48 to the touch.
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 150),
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 38),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              alignment: Alignment.center,
              decoration: ShapeDecoration(
                color: fill.withValues(alpha: isChosen ? 1 : 0),
                shape: RoundedRectangleBorder(
                  borderRadius: const BorderRadius.all(
                    Radius.circular(Radii.button),
                  ),
                  side: BorderSide(
                    width: 1.5,
                    color: edge.withValues(alpha: isChosen ? 1 : 0),
                  ),
                ),
              ),
              child: Text(
                name,
                textAlign: TextAlign.center,
                style: TextStyles.of(context).smallButton
                    .copyWith(color: isChosen ? ink : palette.muted),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
