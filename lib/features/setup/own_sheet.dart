import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../domain/models.dart';
import '../../ui/amount_field.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/choice_field.dart';
import '../../ui/field_label.dart';
import '../../ui/list_row.dart';
import '../../ui/money_format.dart';
import '../../ui/rhythm_name.dart';
import '../../ui/sheet.dart';

/// Something of one's own that comes every month, or a bill every few months.
typedef OwnLine = ({String name, int amount, int every});

/// Every how many months a bill can come at the start. More is on its own page
/// later.
const setupRhythms = [1, 2, 3, 6, 12];

/// Asks for a name and an amount while the app is being set up, where nothing is
/// saved yet. With [hasRhythm] also for how often.
Future<OwnLine?> askOwnLine(
  BuildContext context, {
  required String title,
  required MoneyFormat format,
  bool hasRhythm = false,
}) => showModalBottomSheet<OwnLine>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  isDismissible: false,
  enableDrag: false,
  builder: (context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: _OwnSheet(title: title, format: format, hasRhythm: hasRhythm),
  ),
);

/// How often a bill comes, to choose from.
Future<int?> askRhythm(BuildContext context, {required String title}) =>
    showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SheetBody(
        title: title,
        children: [
          GroupedList(
            margin: EdgeInsets.zero,
            children: [
              for (final every in setupRhythms)
                ListRow(
                  title: rhythmName(Texts.of(context), BillRepeat.month, every),
                  onTap: () => Navigator.pop(context, every),
                ),
            ],
          ),
        ],
      ),
    );

class _OwnSheet extends StatefulWidget {
  const _OwnSheet({
    required this.title,
    required this.format,
    required this.hasRhythm,
  });

  final String title;
  final MoneyFormat format;
  final bool hasRhythm;

  @override
  State<_OwnSheet> createState() => _OwnSheetState();
}

class _OwnSheetState extends State<_OwnSheet> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _amount = TextEditingController();
  var _every = 1;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _done() {
    if (!isComplete(_form)) return;
    Navigator.pop(context, (
      name: _name.text.trim(),
      amount: widget.format.parse(_amount.text)!,
      every: _every,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return Form(
      key: _form,
      child: SheetBody(
        title: widget.title,
        button: MainButton(texts.save, onPressed: _done),
        children: [
          TextFormField(
            controller: _name,
            autofocus: true,
            maxLength: 60,
            textCapitalization: TextCapitalization.sentences,
            enableIMEPersonalizedLearning: false,
            decoration: InputDecoration(
              label: FieldLabel(texts.name),
              counterText: '',
            ),
            autovalidateMode: AutovalidateMode.onUserInteractionIfError,
            validator: (text) =>
                (text ?? '').trim().isEmpty ? texts.nameMissing : null,
          ),
          AmountField(
            controller: _amount,
            format: widget.format,
            label: texts.amount,
            allowZero: false,
          ),
          if (widget.hasRhythm)
            ChoiceField<int>(
              label: texts.billRepeat,
              chosen: _every,
              choices: [
                for (final every in setupRhythms)
                  (every, Text(rhythmName(texts, BillRepeat.month, every))),
              ],
              onChanged: (every) => setState(() => _every = every),
            ),
        ],
      ),
    );
  }
}
