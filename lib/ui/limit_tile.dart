import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'beam.dart';
import 'money_text.dart';
import 'money_format.dart';
import 'palette.dart';

/// An amount beside its limit, if it has one.
class LimitTile extends StatelessWidget {
  const LimitTile({
    required this.name,
    required this.amount,
    required this.limit,
    required this.part,
    required this.format,
    this.canBeOver = true,
    this.onTap,
    super.key,
  });

  final String name;
  final int amount;
  final int? limit;
  final BeamPart part;
  final MoneyFormat format;

  /// Saving more than planned is no problem.
  final bool canBeOver;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final limit = this.limit;
    final isOver = canBeOver && limit != null && amount > limit;
    final numbers = MoneyText(
      limit == null
          ? format(amount)
          : isOver
          ? texts.limitOver(format(amount - limit), format(limit))
          : texts.ofAmount(format(amount), format(limit)),
      style: styles.bodyLarge!.copyWith(
        color: isOver ? Palette.of(context).over : null,
      ),
    );
    final row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 16,
            children: [
              Text(name, style: styles.bodyLarge),
              numbers,
            ],
          ),
          if (limit != null && !format.isHidden)
            PatternBar(
              part: part,
              share: limit == 0 ? 1 : amount / limit,
              isOver: isOver,
            ),
        ],
      ),
    );
    return onTap == null
        ? MergeSemantics(child: row)
        : InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: row,
            ),
          );
  }
}
