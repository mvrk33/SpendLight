import 'package:material_ui/material_ui.dart';

import 'icons.dart';
import 'palette.dart';

/// One colour to choose, with its name below. The name says the same as the
/// colour, and the check says which one is chosen.
class SwatchTile extends StatelessWidget {
  const SwatchTile({
    required this.name,
    required this.isChosen,
    required this.onTap,
    required this.child,
    super.key,
  });

  /// An accent as a dot.
  factory SwatchTile.dot({
    required String name,
    required Color color,
    required Color check,
    required bool isChosen,
    required VoidCallback onTap,
  }) => SwatchTile(
    name: name,
    isChosen: isChosen,
    onTap: onTap,
    child: Builder(
      builder: (context) => Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(width: 1.5, color: Palette.of(context).muted),
        ),
        child: isChosen
            ? LineIcon(AppIcon.check, size: 18, stroke: 2.6, color: check)
            : null,
      ),
    ),
  );

  /// A background as a small page with a sheet on it. A plain dot would look
  /// the same for all of them.
  factory SwatchTile.page({
    required String name,
    required Palette palette,
    required bool isChosen,
    required VoidCallback onTap,
  }) => SwatchTile(
    name: name,
    isChosen: isChosen,
    onTap: onTap,
    child: Builder(
      builder: (context) => Container(
        width: 56,
        height: 36,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: palette.background,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(width: 1.5, color: Palette.of(context).muted),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              top: 18,
              child: ColoredBox(
                color: palette.surface,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Container(height: 4, color: palette.line),
                ),
              ),
            ),
            if (isChosen)
              Center(
                child: LineIcon(
                  AppIcon.check,
                  size: 18,
                  stroke: 2.6,
                  color: palette.ink,
                ),
              ),
          ],
        ),
      ),
    ),
  );

  /// To make an own colour, before there is one.
  factory SwatchTile.none({
    required String name,
    required VoidCallback onTap,
  }) => SwatchTile(
    name: name,
    isChosen: false,
    onTap: onTap,
    child: Builder(
      builder: (context) => Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(width: 1.5, color: Palette.of(context).muted),
        ),
        child: LineIcon(AppIcon.plus, size: 20, color: Palette.of(context).ink),
      ),
    ),
  );

  final String name;
  final bool isChosen;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(13) / 13;
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: isChosen,
      label: name,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: scale > 1.6
              ? 140
              : scale > 1.2
              ? 108
              : 84,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                child,
                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
