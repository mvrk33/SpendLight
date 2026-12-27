import 'package:material_ui/material_ui.dart';

import 'money_tint.dart';
import 'palette.dart';
import 'text_styles.dart';

/// A choice between two or three, next to each other in one round field. The
/// chosen one is filled.
class Segments<T> extends StatelessWidget {
  const Segments({
    required this.values,
    required this.chosen,
    required this.onChanged,
    this.tintOf,
    super.key,
  });

  /// With their names.
  final Map<T, String> values;
  final T chosen;
  final ValueChanged<T> onChanged;

  /// For what has a colour of its own, such as need and want. It is then not
  /// filled in the accent, which could look like the colour of the other one.
  final MoneyTint Function(T value)? tintOf;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      color: Palette.of(context).field,
      shape: const StadiumBorder(),
    ),
    child: Material(
      type: MaterialType.transparency,
      child: Row(
        children: [
          for (final MapEntry(:key, :value) in values.entries)
            Expanded(
              child: _Segment(
                name: value,
                isChosen: key == chosen,
                tint: tintOf?.call(key),
                onTap: () => onChanged(key),
              ),
            ),
        ],
      ),
    ),
  );
}

class _Segment extends StatelessWidget {
  const _Segment({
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
    final tint = this.tint;
    final fill = tint?.tile(palette) ?? palette.chosen;
    final edge = tint?.shape(palette) ?? palette.chosen;
    final ink = tint?.ink(palette) ?? palette.onChosen;
    return Semantics(
      container: true,
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: isChosen,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 150),
            constraints: const BoxConstraints(minHeight: 42),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: ShapeDecoration(
              color: isChosen ? fill : fill.withValues(alpha: 0),
              shape: StadiumBorder(
                side: BorderSide(
                  width: 1.5,
                  color: isChosen ? edge : edge.withValues(alpha: 0),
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
    );
  }
}
