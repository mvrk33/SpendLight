import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/icons.dart';
import '../../ui/list_row.dart';
import '../../ui/money_format.dart';
import '../../ui/palette.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';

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
  required String chosen,
  required ValueChanged<String> onChosen,
}) => _open(
  context,
  _CurrencySheet(title: title, chosen: chosen, onChosen: onChosen),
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
    final texts = Texts.of(context);
    void take(int? day) {
      onChosen(day);
      closeSheet(context);
    }

    return SheetBody(
      title: title,
      children: [
        if (hint case final hint?)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 6),
            child: Text(
              hint,
              textAlign: TextAlign.center,
              style: TextStyles.of(context).bodySoft,
            ),
          ),
        LayoutBuilder(
          builder: (context, box) {
            final columns = (box.maxWidth / 48).floor().clamp(4, 7);
            final width = (box.maxWidth / columns).clamp(48.0, 60.0);
            return Center(
              child: SizedBox(
                width: width * columns,
                child: Wrap(
                  children: [
                    for (var day = 1; day <= days; day++)
                      SizedBox(
                        width: width,
                        height: 50,
                        child: _DayButton(
                          day: day,
                          label: texts.monthStartDay(day),
                          isChosen: day == chosen,
                          onTap: () => take(day),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
        Center(
          child: ChoiceChip(
            label: Text(other),
            selected: chosen == null,
            onSelected: (_) => take(null),
          ),
        ),
      ],
    );
  }
}

class _DayButton extends StatelessWidget {
  const _DayButton({
    required this.day,
    required this.label,
    required this.isChosen,
    required this.onTap,
  });

  final int day;
  final String label;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return Semantics(
      button: true,
      selected: isChosen,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkResponse(
        onTap: onTap,
        radius: 24,
        child: Center(
          child: Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isChosen ? palette.chosen : null,
            ),
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.6,
              child: Text(
                '$day',
                style: TextStyles.of(context).fieldMoney
                    .copyWith(color: isChosen ? palette.onChosen : palette.ink),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CurrencySheet extends StatelessWidget {
  const _CurrencySheet({
    required this.title,
    required this.chosen,
    required this.onChosen,
  });

  final String title;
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
