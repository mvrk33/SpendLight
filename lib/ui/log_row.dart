import 'package:material_ui/material_ui.dart';

import '../domain/models.dart';
import '../l10n/app_localizations.dart';
import 'category_look.dart';
import 'debt_words.dart';
import 'icons.dart';
import 'list_row.dart';
import 'money_format.dart';
import 'money_tint.dart';

/// One thing that happened with money. The same on every page, so that an
/// expense never says something else in another place.
class LogRow extends StatelessWidget {
  const LogRow({
    required this.kind,
    required this.text,
    required this.category,
    required this.amount,
    required this.format,
    required this.onTap,
    this.day,
    this.fromGoal = 0,
    this.cameBack = 0,
    this.billMonth,
    this.note = '',
    this.isShare = false,
    this.isFromBefore = false,
    super.key,
  });

  final LogKind kind;

  /// The note, or the name of a bill, goal or person.
  final String text;

  /// Null for what has none.
  final CategoryLook? category;
  final int amount;
  final MoneyFormat format;
  final VoidCallback? onTap;

  /// Written out, for a list that is not grouped by day.
  final String? day;

  /// What a goal paid, or got back.
  final int fromGoal;
  final int cameBack;

  /// Named when a bill was paid outside its own month.
  final String? billMonth;

  /// What was lent or borrowed for.
  final String note;

  /// Whether an expense is only the user's own share of a bill.
  final bool isShare;

  /// Whether it was owed already, before the app knew of it.
  final bool isFromBefore;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final CategoryLook(name: ownName, :icon, :builtIn, :bucket) =
        category ?? (name: null, icon: null, builtIn: null, bucket: null);
    final name = categoryName(texts, name: ownName, builtIn: builtIn);
    // After the day it is an ordinary word, unless somebody chose it.
    String word(String text) => day == null || text.isEmpty
        ? text
        : text[0].toLowerCase() + text.substring(1);
    // After other words it is one of them as well.
    String next(String text) => text[0].toLowerCase() + text.substring(1);
    final categoryWord = ownName == null ? word(name) : name;
    final tint = categoryTint(bucket: bucket, builtIn: builtIn);

    final (title, details, tile, sign) = switch (kind) {
      LogKind.expense => (
        text.isEmpty ? name : text,
        [
          if (text.isNotEmpty) categoryWord,
          if (isShare)
            text.isEmpty
                ? word(texts.splitYourShare)
                : next(texts.splitYourShare),
          if (fromGoal > 0) texts.fromGoal(format(fromGoal)),
          if (cameBack > 0) texts.cameBack(format(cameBack)),
        ],
        IconTile(
          categoryIcon(icon: icon, builtIn: builtIn),
          tint: tint,
        ),
        '',
      ),
      LogKind.moneyBack => (
        texts.moneyBack,
        [
          text.isEmpty ? categoryWord : text,
          if (fromGoal > 0) texts.intoGoal(format(fromGoal)),
        ],
        const IconTile(AppIcon.undo, tint: MoneyTint.saving),
        '+',
      ),
      LogKind.income => (
        text.isEmpty ? texts.extraIncome : text,
        [if (text.isNotEmpty) word(texts.extraIncome)],
        const IconTile(AppIcon.incoming, tint: MoneyTint.saving),
        '+',
      ),
      LogKind.bill => (
        text,
        [
          if (billMonth case final month?)
            word(texts.billFor(month))
          else
            word(texts.billPaid),
          if (fromGoal > 0) texts.fromGoal(format(fromGoal)),
        ],
        IconTile(
          billIcon(text, icon: icon, builtIn: builtIn),
          tint: tint,
        ),
        '',
      ),
      LogKind.setAside || LogKind.takeOut => (
        text,
        [
          word(
            kind == LogKind.setAside ? texts.goalSetAside : texts.goalTakenOut,
          ),
        ],
        const IconTile(AppIcon.flag, tint: MoneyTint.saving),
        '',
      ),
      LogKind.lent ||
      LogKind.gotBack ||
      LogKind.borrowed ||
      LogKind.paidBack => (
        text,
        [
          word(debtName(texts, DebtMoveKind.values.byName(kind.name))),
          if (note.isNotEmpty) note,
          if (isFromBefore) texts.debtFromBefore,
        ],
        const IconTile(AppIcon.people),
        isIncoming(DebtMoveKind.values.byName(kind.name)) ? '+' : '',
      ),
    };
    final about = [?day, ...details];
    return ListRow(
      onTap: onTap,
      leading: tile,
      title: title,
      details: about.isEmpty ? null : about.join(', '),
      amount: '$sign${format(amount)}',
    );
  }
}
