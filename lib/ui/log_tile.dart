import 'package:material_ui/material_ui.dart';

import '../domain/models.dart';
import '../l10n/app_localizations.dart';
import 'icons.dart';
import 'money_text.dart';
import 'money_format.dart';
import 'large_text.dart';
import 'palette.dart';

/// One thing that happened with money. The same on every list, so that an
/// expense never says something else in another place.
class LogTile extends StatelessWidget {
  const LogTile({
    required this.kind,
    required this.text,
    required this.amount,
    required this.format,
    required this.onTap,
    this.category,
    this.icon,
    this.fromGoal = 0,
    this.cameBack = 0,
    this.billMonth,
    super.key,
  });

  final LogKind kind;

  /// The note, or the name of a bill or goal.
  final String text;
  final int amount;
  final MoneyFormat format;
  final VoidCallback? onTap;

  /// The name and icon of the category.
  final String? category;
  final AppIcon? icon;

  /// What a goal paid, or got back.
  final int fromGoal;
  final int cameBack;

  /// Named when a bill was paid outside its own month.
  final String? billMonth;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final category = this.category ?? '';
    final (title, details, sign) = switch (kind) {
      LogKind.expense => (
        text.isEmpty ? category : text,
        [
          if (text.isNotEmpty) category,
          if (fromGoal > 0) texts.fromGoal(format(fromGoal)),
          if (cameBack > 0) texts.cameBack(format(cameBack)),
        ],
        '',
      ),
      LogKind.moneyBack => (
        texts.moneyBack,
        [
          text.isEmpty ? category : text,
          if (fromGoal > 0) texts.intoGoal(format(fromGoal)),
        ],
        '+',
      ),
      LogKind.income => (
        text.isEmpty ? texts.extraIncome : text,
        [if (text.isNotEmpty) texts.extraIncome],
        '+',
      ),
      LogKind.bill => (
        text,
        [
          if (billMonth case final month?)
            texts.billFor(month)
          else
            texts.billPaid,
          if (fromGoal > 0) texts.fromGoal(format(fromGoal)),
        ],
        '',
      ),
      LogKind.setAside => (text, [texts.goalSetAside], ''),
      LogKind.takeOut => (text, [texts.goalTakenOut], ''),
    };
    final placed = placeAmount(
      context,
      subtitle: details.isEmpty
          ? null
          : MoneyText(details.join(', '), style: styles.labelMedium),
      amount: MoneyText(
        '$sign${format(amount)}',
        style: styles.bodyLarge!.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
    return ListTile(
      onTap: onTap,
      leading: LineIcon(switch (kind) {
        LogKind.moneyBack => AppIcon.undo,
        LogKind.income => AppIcon.incoming,
        LogKind.setAside || LogKind.takeOut => AppIcon.flag,
        _ => icon ?? AppIcon.dots,
      }, color: Palette.of(context).muted),
      title: Text(title, style: styles.bodyLarge),
      subtitle: placed.subtitle,
      trailing: placed.trailing,
    );
  }
}
