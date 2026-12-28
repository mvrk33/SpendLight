import 'package:material_ui/material_ui.dart';

import '../../ui/icons.dart';
import '../../ui/list_row.dart';
import '../../ui/money_format.dart';
import '../../ui/palette.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';
import '../../ui/balanced_text.dart';
import '../../ui/day_grid.dart';

/// Lets a day of the month be tapped, as on a calendar. [other] is what can be
/// chosen instead of a day.
Future<void> pickDay(
  BuildContext context, {
  required String title,
  required int days,
  required int? chosen,
  required String other,
  required ValueChanged<int?> onChosen,
  String? hint,
}) => _open(
  context,
  _DaySheet(
    title: title,
    hint: hint,
    days: days,
    chosen: chosen,
    other: other,
    onChosen: onChosen,
  ),
);

Future<void> pickCurrency(
  BuildContext context, {
  required String title,
  required String hint,
  required String chosen,
  required ValueChanged<String> onChosen,
}) => _open(
  context,
  _CurrencySheet(title: title, hint: hint, chosen: chosen, onChosen: onChosen),
);

Future<void> _open(BuildContext context, Widget sheet) {
  FocusScope.of(context).unfocus();
  return Navigator.push(context, SheetPage(child: sheet).createRoute(context));
}

class _DaySheet extends StatelessWidget {
  const _DaySheet({
    required this.title,
    required this.hint,
    required this.days,
    required this.chosen,
    required this.other,
    required this.onChosen,
  });

  final String title;
  final String? hint;
  final int days;
  final int? chosen;
  final String other;
  final ValueChanged<int?> onChosen;

  @override
  Widget build(BuildContext context) {
    void take(int? day) {
      onChosen(day);
      closeSheet(context);
    }

    return SheetBody(
      title: title,
      children: [
        if (hint case final hint?) _Hint(hint),
        DayGrid(days: days, chosen: chosen, other: other, onChosen: take),
      ],
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 0, 24, 6),
    child: Balanced(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyles.of(context).bodySoft,
      ),
    ),
  );
}

class _CurrencySheet extends StatelessWidget {
  const _CurrencySheet({
    required this.title,
    required this.hint,
    required this.chosen,
    required this.onChosen,
  });

  final String title;
  final String hint;
  final String chosen;
  final ValueChanged<String> onChosen;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final locale = Localizations.localeOf(context);
    return SheetBody(
      title: title,
      spacing: 0,
      children: [
        _Hint(hint),
        // The one that is chosen comes first, however long the list is.
        for (final code in {chosen, ...currencies})
          MergeSemantics(
            child: Semantics(
              selected: code == chosen,
              child: ListRow(
                title: code,
                minHeight: 50,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                leading: SizedBox(
                  width: 52,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _signOf(code, locale),
                      style: TextStyles.of(context).rowMoney
                          .copyWith(color: palette.muted),
                    ),
                  ),
                ),
                trailing: code == chosen
                    ? LineIcon(
                        AppIcon.check,
                        size: 22,
                        stroke: 2.4,
                        color: palette.link,
                      )
                    : null,
                onTap: () {
                  onChosen(code);
                  closeSheet(context);
                },
              ),
            ),
          ),
      ],
    );
  }
}

String _signOf(String code, Locale locale) {
  final sign = MoneyFormat(code, locale).signAround;
  return '${sign.before}${sign.after}'.trim();
}

/// Looks like a field and opens a sheet instead of the keyboard.
class PickField extends StatelessWidget {
  const PickField({
    required this.label,
    required this.value,
    required this.onTap,
    super.key,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: InputDecorator(
          decoration: InputDecoration(labelText: label),
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ),
    ),
  );
}
