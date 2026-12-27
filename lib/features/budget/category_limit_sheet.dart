import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/calendar.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/category_look.dart';
import '../../ui/sheet.dart';

/// A monthly limit for one category.
class CategoryLimitSheet extends ConsumerStatefulWidget {
  const CategoryLimitSheet({this.categoryId, super.key});

  final String? categoryId;

  @override
  ConsumerState<CategoryLimitSheet> createState() => _CategoryLimitSheetState();
}

class _CategoryLimitSheetState extends ConsumerState<CategoryLimitSheet>
    with SavesOnce {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  late final Period _period = ref.read(currentPeriodProvider);
  late String? _categoryId = widget.categoryId;
  var _isFilled = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save(int? amount) => ref.read(goalStoreProvider).setLimits({
    _categoryId!: amount,
  }, period: _period);

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final format = ref.watch(moneyFormatProvider);
    final data = ref.watch(monthDataProvider(_period)).value;
    final all = ref.watch(allCategoriesProvider).value;
    if (data == null || all == null || all.isEmpty) {
      return const SizedBox(height: 200);
    }
    final choices = [
      for (final c in all)
        if (c.id == _categoryId ||
            (c.archivedAt == null && !data.limits.containsKey(c.id)))
          c,
    ];
    _categoryId ??= choices.firstOrNull?.id;
    if (!_isFilled) {
      _isFilled = true;
      if (data.limits[_categoryId] case final limit?) {
        _amount.text = format.editable(limit);
      }
    }

    return Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            SheetTitle(texts.budgetCategory),
            Text(
              texts.budgetBody,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            DropdownButtonFormField<String>(
              initialValue: _categoryId,
              isExpanded: true,
              style: Theme.of(context).textTheme.bodyLarge,
              decoration: InputDecoration(labelText: texts.category),
              items: [
                for (final c in choices)
                  DropdownMenuItem(
                    value: c.id,
                    child: Text(
                      categoryName(texts, name: c.name, builtIn: c.builtIn),
                    ),
                  ),
              ],
              onChanged: widget.categoryId != null
                  ? null
                  : (id) => _categoryId = id,
            ),
            AmountField(
              controller: _amount,
              format: format,
              label: '${texts.budgetLimit} (${format.currency})',
              autofocus: true,
            ),
            saveError,
            FilledButton(
              onPressed: isSaving
                  ? null
                  : () {
                      if (_form.currentState!.validate()) {
                        saveOnce(() => _save(format.parse(_amount.text)));
                      }
                    },
              child: Text(texts.save),
            ),
            if (data.limits.containsKey(widget.categoryId))
              TextButton(
                onPressed: isSaving ? null : () => saveOnce(() => _save(null)),
                child: Text(texts.budgetRemove),
              ),
          ],
        ),
      ),
    );
  }
}
