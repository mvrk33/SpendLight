import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../state/shortcuts.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/money_tint.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';

/// Splitting, loans, events and limits in one row, or in two with large text.
class MonthShortcuts extends ConsumerWidget {
  const MonthShortcuts({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final loans = ref.watch(loansPathProvider);
    final events = ref.watch(eventsPathProvider);
    final all = [
      _Shortcut(
        icon: AppIcon.split,
        tint: MoneyTint.need,
        name: texts.shortcutSplit,
        label: texts.lineLent,
        onTap: () => context.push('/people'),
      ),
      _Shortcut(
        icon: AppIcon.bank,
        tint: MoneyTint.need,
        name: texts.loansTitle,
        onTap: () => context.push(loans),
      ),
      _Shortcut(
        icon: AppIcon.fireworks,
        tint: MoneyTint.want,
        name: texts.shortcutEvents,
        label: texts.occasionsTitle,
        onTap: () => context.push(events),
      ),
      _Shortcut(
        icon: AppIcon.flag,
        tint: MoneyTint.want,
        name: texts.sectionLimits,
        onTap: () => context.push('/budget'),
      ),
    ];
    final isLarge = hasLargeText(context);
    final rows = isLarge ? [all.sublist(0, 2), all.sublist(2)] : [all];
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 0),
      child: Column(
        children: [
          for (final row in rows)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [for (final one in row) Expanded(child: one)],
            ),
        ],
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.icon,
    required this.tint,
    required this.name,
    required this.onTap,
    this.label,
  });

  final AppIcon icon;
  final MoneyTint tint;
  final String name;

  /// For a screen reader, where one short word says too little.
  final String? label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Radii.card),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          child: Column(
            spacing: 5,
            children: [
              IconTile.category(icon, tint: tint),
              // Smaller rather than on two lines.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  name,
                  semanticsLabel: label,
                  style: TextStyles.of(context).categoryName,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
