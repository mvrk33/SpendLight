/// The small sheets that open on top of the page for an expense.
library;

import 'package:material_ui/material_ui.dart';

import '../../data/stores/occasion_store.dart';
import '../../domain/debts.dart';
import '../../domain/occasions.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/amount_field.dart';
import '../../ui/balanced_text.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/goal_field.dart';
import '../../ui/icons.dart';
import '../../ui/list_row.dart';
import '../../ui/money_format.dart';
import '../../ui/money_text.dart';
import '../../ui/money_tint.dart';
import '../../ui/occasion_look.dart';
import '../../ui/palette.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';
import 'split_sheet.dart';

Future<T?> _ask<T>(BuildContext context, Widget sheet) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 560),
      sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      builder: (context) => Padding(
        // Keeps the field above the keyboard.
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: sheet,
      ),
    );

enum HintAnswer {
  /// Only this one.
  hide,

  /// All of its kind.
  stop,
}

/// Says why something is offered, and how to be rid of it.
Future<HintAnswer?> askAboutHint(
  BuildContext context, {
  required String reason,
  required String hide,
}) => _ask(
  context,
  Builder(
    builder: (context) {
      final texts = Texts.of(context);
      return SheetBody(
        title: texts.suggestions,
        children: [
          Balanced(
            child: Text(
              reason,
              textAlign: TextAlign.center,
              style: TextStyles.of(context).label,
            ),
          ),
          MainButton(
            hide,
            onPressed: () => Navigator.pop(context, HintAnswer.hide),
          ),
          MainButton(
            texts.suggestionsStop,
            kind: MainButtonKind.outline,
            onPressed: () => Navigator.pop(context, HintAnswer.stop),
          ),
        ],
      );
    },
  ),
);

/// Asks who shares a bill of [typed]. Null when the question was closed.
/// [onOnlyLend] is for money that is lent without a bill.
Future<SplitAnswer?> askSplit(
  BuildContext context, {
  required int typed,
  required BillSplit? split,
  VoidCallback? onOnlyLend,
}) => _ask(
  context,
  SplitSheet(typed: typed, split: split, onOnlyLend: onOnlyLend),
);

/// Which goal pays. Its ID is null for the money of the month.
typedef Payer = ({String? id});

/// Asks who pays. [icons] are those of the goals, by ID, and without [format]
/// their amounts are left out.
Future<Payer?> askPayer(
  BuildContext context, {
  required List<GoalChoice> choices,
  required Map<String, AppIcon> icons,
  required String? chosen,
  required MoneyFormat? format,
}) => _ask(
  context,
  Builder(
    builder: (context) {
      final texts = Texts.of(context);
      Widget row(
        String? id,
        String name, {
        required AppIcon icon,
        required MoneyTint tint,
        int? available,
      }) => Semantics(
        inMutuallyExclusiveGroup: true,
        selected: id == chosen,
        child: ListRow(
          leading: IconTile(icon, tint: tint),
          title: name,
          amount: available == null ? null : format?.call(available),
          trailing: SizedBox(
            width: 22,
            child: id == chosen
                ? LineIcon(
                    AppIcon.check,
                    size: 22,
                    stroke: 2.4,
                    color: Palette.of(context).link,
                  )
                : null,
          ),
          onTap: () => Navigator.pop(context, (id: id)),
        ),
      );
      return SheetBody(
        title: texts.payFrom,
        children: [
          GroupedList(
            margin: EdgeInsets.zero,
            children: [
              row(
                null,
                texts.payFromMonth,
                icon: AppIcon.wallet,
                tint: MoneyTint.neutral,
              ),
              for (final goal in choices)
                row(
                  goal.id,
                  goal.name,
                  icon: icons[goal.id] ?? AppIcon.flag,
                  tint: MoneyTint.saving,
                  available: goal.available,
                ),
            ],
          ),
        ],
      );
    },
  ),
);

/// Asks what an expense is for: an occasion as a whole, one of its costs, or
/// none. A cost that is settled is left out unless it is [chosen].
Future<OccasionPlace?> askOccasion(
  BuildContext context, {
  required List<OccasionView> choices,
  required OccasionPlace chosen,
}) => _ask(
  context,
  Builder(
    builder: (context) {
      final texts = Texts.of(context);
      Widget row(OccasionPlace place, String name, {AppIcon? icon}) =>
          Semantics(
            inMutuallyExclusiveGroup: true,
            selected: place == chosen,
            child: ListRow(
              // The costs of an occasion stand below its name.
              leading: icon == null
                  ? const SizedBox(width: 38)
                  : IconTile(icon),
              title: name,
              trailing: SizedBox(
                width: 22,
                child: place == chosen
                    ? LineIcon(
                        AppIcon.check,
                        size: 22,
                        stroke: 2.4,
                        color: Palette.of(context).link,
                      )
                    : null,
              ),
              onTap: () => Navigator.pop(context, place),
            ),
          );
      return SheetBody(
        title: texts.occasionAsk,
        children: [
          for (final view in choices)
            GroupedList(
              margin: EdgeInsets.zero,
              children: [
                row(
                  (id: view.id, costId: null),
                  view.name,
                  icon: occasionIcon(view.row.kind),
                ),
                for (final cost in view.costs)
                  if (!cost.sum.isSettled || cost.id == chosen.costId)
                    row((id: view.id, costId: cost.id), cost.name),
              ],
            ),
          GroupedList(
            margin: EdgeInsets.zero,
            children: [row(nowhere, texts.occasionNotFor, icon: AppIcon.close)],
          ),
        ],
      );
    },
  ),
);

/// Asks how much of a card bill of [bill] was logged before, and returns that.
/// A card bill mostly repeats purchases that were logged already.
Future<int?> askLogged(
  BuildContext context, {
  required int bill,
  required MoneyFormat format,
}) => _ask(context, _CardSheet(bill: bill, format: format));

class _CardSheet extends StatefulWidget {
  const _CardSheet({required this.bill, required this.format});

  final int bill;
  final MoneyFormat format;

  @override
  State<_CardSheet> createState() => _CardSheetState();
}

class _CardSheetState extends State<_CardSheet> {
  final _form = GlobalKey<FormState>();
  final _logged = TextEditingController(text: '0');

  @override
  void dispose() {
    _logged.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final format = widget.format;
    final logged = format.parse(_logged.text);
    final adds = logged == null ? null : widget.bill - logged;
    final amount = adds == null ? '' : format(adds);
    return Form(
      key: _form,
      child: SheetBody(
        title: texts.cardTitle,
        button: MainButton(
          texts.save,
          onPressed: () {
            if (!isComplete(_form)) return;
            Navigator.pop(context, format.parse(_logged.text));
          },
        ),
        children: [
          Balanced(
            child: Text(
              texts.cardBody,
              textAlign: TextAlign.center,
              style: styles.label,
            ),
          ),
          AmountField(
            controller: _logged,
            format: format,
            label: texts.cardLogged,
            isMain: true,
            autofocus: true,
            onChanged: (_) => setState(() {}),
          ),
          // What will really be saved, before it is.
          MoneyText(
            adds == null
                ? ''
                : adds > 0
                ? texts.cardAdds(amount)
                : texts.cardNothing,
            strong: [amount],
            textAlign: TextAlign.center,
            style: styles.label,
          ),
        ],
      ),
    );
  }
}
