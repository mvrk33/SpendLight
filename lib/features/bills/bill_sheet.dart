import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../domain/calendar.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/category_look.dart';
import '../../ui/dates.dart';
import '../../ui/sheet.dart';

/// Adds a fixed expense, or edits one in the month being shown.
class BillSheet extends ConsumerStatefulWidget {
  const BillSheet({this.itemId, super.key});

  final String? itemId;

  @override
  ConsumerState<BillSheet> createState() => _BillSheetState();
}

enum _PaidChoice { keep, remove }

class _BillSheetState extends ConsumerState<BillSheet> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _planned = TextEditingController();
  final _actual = TextEditingController();
  FixedItemRow? _item;
  var _ready = false;
  var _status = FixedStatus.open;
  var _categoryId = 'builtin-home';
  int? _dueDay;
  String? _lastMonth;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final id = widget.itemId;
    if (id != null) {
      final store = ref.read(ledgerStoreProvider);
      final item = await store.fixedItem(id);
      final series = item == null ? null : await store.seriesOf(item);
      if (!mounted) return;
      if (item == null) {
        Navigator.pop(context);
        return;
      }
      final format = ref.read(moneyFormatProvider);
      _item = item;
      _name.text = item.name;
      _planned.text = format.editable(item.planned);
      _actual.text = format.editable(item.actual ?? item.planned);
      _status = item.status;
      _categoryId = item.categoryId;
      _dueDay = series!.dueDay;
      _lastMonth = series.lastMonth;
    }
    setState(() => _ready = true);
  }

  @override
  void dispose() {
    _name.dispose();
    _planned.dispose();
    _actual.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final format = ref.read(moneyFormatProvider);
    final store = ref.read(ledgerStoreProvider);
    final period = ref.read(shownPeriodProvider);
    final calendar = await ref.read(calendarProvider.future);
    final planned = format.parse(_planned.text)!;
    final item = _item;

    if (item == null) {
      await ref.read(settingsStoreProvider).setCurrency(format.currency);
      await store.addFixed(
        period: period,
        calendar: calendar,
        name: _name.text.trim(),
        planned: planned,
        categoryId: _categoryId,
        dueDay: _dueDay,
        lastMonth: _lastMonth,
      );
    } else {
      await store.updateFixed(
        item,
        period: period,
        calendar: calendar,
        name: _name.text.trim(),
        planned: planned,
        categoryId: _categoryId,
        dueDay: _dueDay,
        lastMonth: _lastMonth,
      );
      await switch (_status) {
        FixedStatus.open => store.markOpen(item.id),
        FixedStatus.skipped => store.markSkipped(item.id),
        FixedStatus.paid => store.markPaid(
          item.id,
          actual: format.parse(_actual.text),
        ),
      };
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete(FixedItemRow item) async {
    final texts = Texts.of(context);
    final store = ref.read(ledgerStoreProvider);
    final messenger = ScaffoldMessenger.of(context);

    if (item.status == FixedStatus.paid) {
      final amount = ref.read(moneyFormatProvider)(item.actual ?? item.planned);
      final choice = await showDialog<_PaidChoice>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(texts.deletePaidTitle(item.name)),
          content: Text(texts.deletePaidBody(amount)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(texts.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, _PaidChoice.remove),
              child: Text(texts.removePayment),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, _PaidChoice.keep),
              child: Text(texts.keepAsSpending),
            ),
          ],
        ),
      );
      if (choice == null) return;
      if (choice == _PaidChoice.keep) {
        final period = ref.read(shownPeriodProvider);
        final today = ref.read(todayProvider);
        await store.moveFixedToSpending(
          item,
          item.dueDate ?? (period.contains(today) ? today : period.start),
        );
        if (mounted) Navigator.pop(context);
        return;
      }
    }
    await store.deleteFixed(item.id);
    showUndo(
      messenger,
      texts,
      texts.deletedFixed(item.name),
      () => store.restoreFixed(item.id),
    );
    if (mounted) Navigator.pop(context);
  }

  /// The month shown and the ten years after it, plus one chosen earlier.
  List<(String, String)> _endMonths(BuildContext context) {
    final calendar =
        ref.read(calendarProvider).value ?? MonthCalendar(const StartDay(1));
    var period = ref.read(shownPeriodProvider);
    final months = <(String, String)>[];
    for (var i = 0; i < 120; i++) {
      months.add((period.id, monthName(context, period)));
      period = calendar.after(period);
    }
    final chosen = _lastMonth;
    if (chosen != null && !months.any((m) => m.$1 == chosen)) {
      final [year, month] = chosen.split('-').map(int.parse).toList();
      months.insert(0, (chosen, monthOfYear(context, year, month)));
    }
    return months;
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final format = ref.watch(moneyFormatProvider);
    final categories = ref.watch(categoriesProvider).value ?? const [];
    if (!_ready || categories.isEmpty) return const SizedBox(height: 200);
    final item = _item;

    return Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            SheetTitle(item == null ? texts.addFixed : texts.editFixed),
            TextFormField(
              controller: _name,
              autofocus: item == null,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: texts.name),
              maxLength: 60,
              buildCounter: (
                _, {
                required currentLength,
                required isFocused,
                required maxLength,
              }) => null,
              validator: (text) =>
                  (text ?? '').trim().isEmpty ? texts.nameMissing : null,
            ),
            AmountField(
              controller: _planned,
              format: format,
              label: '${texts.amount} (${format.currency})',
            ),
            DropdownButtonFormField<String>(
              initialValue: categories.any((c) => c.id == _categoryId)
                  ? _categoryId
                  : null,
              isExpanded: true,
              decoration: InputDecoration(labelText: texts.category),
              items: [
                for (final c in categories)
                  DropdownMenuItem(
                    value: c.id,
                    child: Text(
                      categoryName(texts, name: c.name, builtIn: c.builtIn),
                    ),
                  ),
              ],
              onChanged: (id) => _categoryId = id!,
            ),
            DropdownButtonFormField<int?>(
              initialValue: _dueDay,
              isExpanded: true,
              decoration: InputDecoration(labelText: texts.dueDay),
              items: [
                DropdownMenuItem(value: null, child: Text(texts.noDueDay)),
                for (var day = 1; day <= 31; day++)
                  DropdownMenuItem(value: day, child: Text('$day')),
              ],
              onChanged: (day) => _dueDay = day,
            ),
            DropdownButtonFormField<String?>(
              initialValue: _lastMonth,
              isExpanded: true,
              decoration: InputDecoration(labelText: texts.lastPayment),
              items: [
                DropdownMenuItem(value: null, child: Text(texts.noLastPayment)),
                for (final (id, name) in _endMonths(context))
                  DropdownMenuItem(value: id, child: Text(name)),
              ],
              onChanged: (month) => _lastMonth = month,
            ),
            if (item != null) ...[
              SegmentedButton<FixedStatus>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: FixedStatus.open,
                    label: Text(texts.statusOpen),
                  ),
                  ButtonSegment(
                    value: FixedStatus.paid,
                    label: Text(texts.statusPaid),
                  ),
                  ButtonSegment(
                    value: FixedStatus.skipped,
                    label: Text(texts.statusSkipped),
                  ),
                ],
                selected: {_status},
                onSelectionChanged: (chosen) =>
                    setState(() => _status = chosen.single),
              ),
              if (_status == FixedStatus.paid)
                AmountField(
                  controller: _actual,
                  format: format,
                  label: texts.actualAmount,
                ),
            ],
            FilledButton(onPressed: _save, child: Text(texts.save)),
            if (item != null)
              TextButton(
                onPressed: () => _delete(item),
                child: Text(texts.delete),
              ),
          ],
        ),
      ),
    );
  }
}
