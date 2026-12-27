import 'package:material_ui/material_ui.dart';

import 'large_text.dart';
import 'palette.dart';
import 'text_styles.dart';

/// One of a few short answers, all to be seen at once. Large words stand below
/// each other.
class PillChoice<T> extends StatelessWidget {
  const PillChoice({
    required this.choices,
    required this.chosen,
    required this.onChanged,
    super.key,
  });

  final List<(T, String)> choices;
  final T chosen;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final isLarge = hasLargeText(context);
    final parts = [
      for (final (value, name) in choices)
        _Part(
          name: name,
          isChosen: value == chosen,
          onTap: () => onChanged(value),
        ),
    ];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Material(
        color: Palette.of(context).field,
        borderRadius: BorderRadius.circular(isLarge ? 30 : 24),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 5,
            vertical: isLarge ? 5 : 0,
          ),
          child: isLarge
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
    required this.onTap,
  });

  final String name;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: isChosen,
        inMutuallyExclusiveGroup: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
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
                color: palette.chosen.withValues(alpha: isChosen ? 1 : 0),
                shape: const StadiumBorder(),
              ),
              child: Text(
                name,
                textAlign: TextAlign.center,
                style: TextStyles.of(context).smallButton.copyWith(
                  color: isChosen ? palette.onChosen : palette.muted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
