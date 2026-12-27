import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/cards.dart';
import '../../ui/icons.dart';
import '../../ui/palette.dart';
import '../../ui/text_styles.dart';

/// What happens one after the other, on one card. Only the current step shows
/// what there is to do, so that it is clear how far it goes.
class Steps extends StatelessWidget {
  const Steps({
    required this.titles,
    required this.current,
    required this.child,
    super.key,
  });

  final List<String> titles;
  final int current;

  /// What to do in the [current] step.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final styles = TextStyles.of(context);
    // Keeps the numbers beside the first line of large titles.
    final drop = math.max(MediaQuery.textScalerOf(context).scale(10) - 10, 0.0);
    return SurfaceCard(
      padding: const EdgeInsetsDirectional.fromSTEB(15, 17, 17, 17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, title) in titles.indexed)
            Stack(
              clipBehavior: Clip.none,
              children: [
                if (index < titles.length - 1)
                  PositionedDirectional(
                    start: 14,
                    top: 35 + drop,
                    bottom: 5 - drop,
                    width: 2,
                    child: ColoredBox(
                      color: index < current ? palette.link : palette.line,
                    ),
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: drop),
                      child: _Number(
                        index + 1,
                        isDone: index < current,
                        isCurrent: index == current,
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          top: 5,
                          bottom: index < titles.length - 1 ? 24 : 3,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              title,
                              style: index > current
                                  ? styles.settingTitle.copyWith(
                                      color: styles.muted,
                                    )
                                  : styles.rowTitle,
                            ),
                            if (index == current) ...[
                              const SizedBox(height: 12),
                              child,
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Number extends StatelessWidget {
  const _Number(this.number, {required this.isDone, required this.isCurrent});

  final int number;
  final bool isDone;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDone
            ? palette.check
            : isCurrent
            ? palette.chosen
            : null,
        border: isDone || isCurrent
            ? null
            : Border.all(color: palette.quiet, width: 1.5),
      ),
      child: isDone
          ? LineIcon(
              AppIcon.check,
              size: 18,
              stroke: 2.6,
              color: palette.onCheck,
              label: Texts.of(context).done,
            )
          // The circle does not grow, so neither does its number.
          : Text(
              '$number',
              textScaler: TextScaler.noScaling,
              style: TextStyles.of(context).smallButton.copyWith(
                color: isCurrent ? palette.onChosen : palette.muted,
              ),
            ),
    );
  }
}
