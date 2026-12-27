import 'package:material_ui/material_ui.dart';

import '../../ui/icons.dart';
import '../../ui/palette.dart';

/// Says where something ended up after it was moved, for people who do not see
/// it jump.
class MovedNote extends StatelessWidget {
  const MovedNote(this.text, {super.key});

  final String? text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(text ?? '', style: Theme.of(context).textTheme.labelMedium),
    ),
  );
}

/// A name with its controls, which move below it when the text is large.
class ArrangeRow extends StatelessWidget {
  const ArrangeRow({
    required this.name,
    required this.controls,
    this.icon,
    this.hint,
    super.key,
  });

  final String name;
  final String? hint;
  final AppIcon? icon;
  final List<Widget> controls;

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;
    final hint = this.hint;
    final icon = this.icon;
    final isLarge = MediaQuery.textScalerOf(context).scale(10) > 13;
    final label = Row(
      spacing: 16,
      children: [
        if (icon != null) LineIcon(icon, color: Palette.of(context).ink),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: styles.bodyLarge),
              if (hint != null) Text(hint, style: styles.labelMedium),
            ],
          ),
        ),
      ],
    );
    final buttons = Row(mainAxisSize: MainAxisSize.min, children: controls);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
        child: isLarge
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  label,
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: buttons,
                  ),
                ],
              )
            : Row(
                children: [
                  Expanded(child: label),
                  buttons,
                ],
              ),
      ),
    );
  }
}
