import 'package:material_ui/material_ui.dart';

import '../domain/models.dart';
import '../l10n/app_localizations.dart';
import 'icons.dart';
import 'list_row.dart';
import 'money_format.dart';
import 'money_tint.dart';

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
    this.tint = MoneyTint.neutral,
    this.day,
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

  /// The name, icon and colour of the category.
  final String? category;
  final AppIcon? icon;
  final MoneyTint tint;

  /// Written out, for a list that is not grouped by day.
  final String? day;

  /// What a goal paid, or got back.
  final int fromGoal;
  final int cameBack;

  /// Named when a bill was paid outside its own month.
  final String? billMonth;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final category = this.category ?? '';
    final (title, about, sign) = switch (kind) {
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
    final details = [?day, ...about];
    return ListRow(
      onTap: onTap,
      leading: switch (kind) {
        LogKind.moneyBack => const IconTile(AppIcon.undo),
        LogKind.income => const IconTile(
          AppIcon.incoming,
          tint: MoneyTint.saving,
        ),
        LogKind.setAside ||
        LogKind.takeOut => const IconTile(AppIcon.flag, tint: MoneyTint.saving),
        LogKind.expense ||
        LogKind.bill => IconTile(icon ?? AppIcon.dots, tint: tint),
      },
      title: title,
      details: details.isEmpty ? null : details.join(', '),
      amount: '$sign${format(amount)}',
    );
  }
}
