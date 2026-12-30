import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../domain/card_due.dart';
import '../../domain/models.dart';
import '../../domain/note_key.dart';
import '../../l10n/app_localizations.dart';
import '../../state/month_starter.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/balanced_text.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/category_look.dart';
import '../../ui/dates.dart';
import '../../ui/list_row.dart';
import '../../ui/money_text.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';

/// Something that can be part of the bill of a card and counts by itself.
typedef _Part = ({String id, String name, String details, int amount});

/// What a card asks for this month. All of it is typed as the bank says it, and
/// what counts already is ticked, so that nobody has to add anything up.
class CardDueSheet extends ConsumerStatefulWidget {
  const CardDueSheet({required this.itemId, super.key});

  final String itemId;

  @override
  ConsumerState<CardDueSheet> createState() => _CardDueSheetState();
}

class _CardDueSheetState extends ConsumerState<CardDueSheet> with SavesOnce {
  final _form = GlobalKey<FormState>();
  final _due = TextEditingController();
  FixedItemRow? _item;
  var _parts = <_Part>[];
  final _ticked = <String>{};
  int? _last;
  var _isTooMuch = false;

  /// A purchase is on the bill of this month or of the next one.
  static const _daysBack = 50;

  /// More than that is not looked through on a phone.
  static const _most = 80;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_item == null) _load();
  }

  Future<void> _load() async {
    final texts = Texts.of(context);
    final ledger = ref.read(ledgerStoreProvider);
    final settings = ref.read(settingsStoreProvider);
    final item = await ledger.fixedItem(widget.itemId);
    if (!mounted || _item != null) return;
    if (item == null) return closeSheet(context);
    final calendar = await settings.calendar();
    final period = await ledger.periodOf(item.monthId);
    final before = calendar.before(period);
    final month = await ledger.month(period, calendar);
    final last = await ledger.month(before, calendar);
    final earlier = await ledger.month(calendar.before(before), calendar);
    final dues = await settings.cardDues();
    if (!mounted || _item != null) return;
    final elsewhere = {
      for (final MapEntry(:key, :value) in dues.entries)
        if (key != item.id) ...value.parts,
    };
    final today = ref.read(todayProvider);
    String nameOf(String note, String? categoryId) {
      if (note.trim().isNotEmpty) return note.trim();
      final category = month.categories[categoryId];
      return categoryName(
        texts,
        name: category?.name,
        builtIn: category?.builtIn,
      );
    }

    final bills = [
      for (final one in month.fixed)
        if (one.id != item.id &&
            one.status != FixedStatus.skipped &&
            month.categories[one.categoryId]?.builtIn == 'loans')
          (
            id: one.id,
            name: one.name,
            details: texts.loanEmi,
            amount: one.actual ?? one.planned,
          ),
    ];
    final bought =
        [
          for (final data in [month, last, earlier])
            for (final entry in data.entries)
              if (entry.kind == EntryKind.expense &&
                  entry.day <= today &&
                  today.daysSince(entry.day) <= _daysBack &&
                  data.categories[entry.categoryId]?.builtIn != 'cardBill')
                entry,
        ]..sort((a, b) {
          final byDay = b.day.compareTo(a.day);
          return byDay != 0 ? byDay : b.createdAt.compareTo(a.createdAt);
        });
    final parts = <_Part>[
      ...bills,
      for (final entry in bought.take(_most))
        (
          id: entry.id,
          name: nameOf(entry.note, entry.categoryId),
          details: shortDate(context, entry.day),
          amount: entry.amount,
        ),
    ].where((part) => !elsewhere.contains(part.id)).toList();
    final words = cardWords(item.name);
    final known = dues[item.id];
    final lastItem = last.fixed
        .where((one) => one.seriesId == item.seriesId)
        .lastOrNull;
    // What was bought with this card before is mostly bought with it again.
    final partsBefore = dues[lastItem?.id]?.parts ?? const <String>{};
    final usual = {
      for (final entry in bought)
        if (partsBefore.contains(entry.id) && entry.note.trim().isNotEmpty)
          noteKey(entry.note),
    };
    setState(() {
      _item = item;
      _parts = parts;
      _last = lastItem == null
          ? null
          : dues[lastItem.id]?.due ?? lastItem.actual ?? lastItem.planned;
      if (known != null) {
        _due.text = ref.read(moneyFormatProvider).plain(known.due);
        _ticked.addAll(known.parts);
      } else {
        // "Phone on HDFC" is part of the HDFC card.
        _ticked.addAll([
          for (final part in parts)
            if (cardWords(part.name).intersection(words).isNotEmpty ||
                usual.contains(noteKey(part.name)))
              part.id,
        ]);
      }
    });
  }

  @override
  void dispose() {
    _due.dispose();
    super.dispose();
  }

  int get _counted => _parts
      .where((part) => _ticked.contains(part.id))
      .fold(0, (sum, part) => sum + part.amount);

  Future<void> _save(int due) async {
    final item = _item!;
    final card = CardDue(
      due: due,
      counted: _counted,
      parts: {
        for (final part in _parts)
          if (_ticked.contains(part.id)) part.id,
      },
    );
    await ref.read(ledgerStoreProvider).setPlanned(item.id, card.rest);
    await ref.read(settingsStoreProvider).setCardDue(item.id, card);
  }

  void _submit() {
    if (isSaving || !isComplete(_form)) return;
    final due = ref.read(moneyFormatProvider).parse(_due.text)!;
    if (_counted > due) return setState(() => _isTooMuch = true);
    saveOnce(() => _save(due)).ignore();
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final format = ref.watch(moneyFormatProvider);
    // So that it is known by the time this closes.
    ref.watch(cardDuesProvider);
    final item = _item;
    if (item == null) return const SizedBox(height: 240);
    final due = format.parse(_due.text);
    final rest = due == null ? null : due - _counted;
    final amount = rest == null || rest < 0 ? '' : format(rest);
    return Form(
      key: _form,
      child: SheetBody(
        title: item.name,
        problem: saveError,
        button: MainButton(texts.save, onPressed: isSaving ? null : _submit),
        children: [
          AmountField(
            controller: _due,
            format: format,
            label: texts.cardDueWhole,
            helper: switch (_last) {
              final last? => texts.cardDueLast(format(last)),
              null => null,
            },
            isMain: true,
            autofocus: true,
            onChanged: (_) => setState(() => _isTooMuch = false),
          ),
          MoneyText(
            rest == null
                ? ''
                : rest < 0
                ? texts.cardDueTooMuch
                : texts.cardDueCounts(amount),
            strong: [amount],
            textAlign: TextAlign.center,
            style: _isTooMuch
                ? styles.label.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  )
                : styles.label,
          ),
          if (_parts.isNotEmpty) ...[
            Balanced(
              child: Text(
                texts.cardDueTick,
                textAlign: TextAlign.center,
                style: styles.bodySoft,
              ),
            ),
            GroupedList(
              margin: EdgeInsets.zero,
              children: [
                for (final part in _parts)
                  ListRow(
                    key: ValueKey(part.id),
                    leading: CheckCircle(
                      isOn: _ticked.contains(part.id),
                      label: part.name,
                      onChanged: (_) => _tick(part),
                    ),
                    title: part.name,
                    details: part.details,
                    amount: format(part.amount),
                    onTap: () => _tick(part),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _tick(_Part part) => setState(() {
    _isTooMuch = false;
    if (!_ticked.remove(part.id)) _ticked.add(part.id);
  });
}
