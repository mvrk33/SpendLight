import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../domain/calendar.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/buttons.dart';
import '../../ui/category_look.dart';
import '../../ui/icons.dart';
import '../../ui/limit_bar.dart';
import '../../ui/money_tint.dart';
import '../../ui/palette.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';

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

  static MoneyTint _tintOf(CategoryRow category) =>
      categoryTint(bucket: category.bucket, builtIn: category.builtIn);

  Future<void> _save(int? amount) => ref.read(goalStoreProvider).setLimits({
    _categoryId!: amount,
  }, period: _period);

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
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

    final chosen = all.where((c) => c.id == _categoryId).firstOrNull;
    final limit = _amount.text.trim().isEmpty
        ? null
        : format.parse(_amount.text);

    return Form(
      key: _form,
      child: SheetBody(
        title: texts.budgetCategory,
        button: MainButton(
          texts.save,
          onPressed: isSaving
              ? null
              : () {
                  if (_form.currentState!.validate()) {
                    saveOnce(() => _save(format.parse(_amount.text)));
                  }
                },
        ),
        children: [
          Text(texts.budgetBody, style: styles.bodySoft),
          if (widget.categoryId == null)
            DropdownButtonFormField<String>(
              initialValue: _categoryId,
              isExpanded: true,
              style: styles.body,
              icon: const LineIcon(AppIcon.down, size: 20),
              decoration: InputDecoration(labelText: texts.category),
              items: [
                for (final c in choices)
                  DropdownMenuItem(
                    value: c.id,
                    child: Row(
                      children: [
                        LineIcon(
                          categoryIcon(icon: c.icon, builtIn: c.builtIn),
                          size: 22,
                          color: _tintOf(c).ink(Palette.of(context)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            categoryName(
                              texts,
                              name: c.name,
                              builtIn: c.builtIn,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
              onChanged: (id) => setState(() => _categoryId = id),
            ),
          // What was spent so far, against the limit as it is typed.
          if (chosen != null)
            Row(
              children: [
                IconTile(
                  categoryIcon(icon: chosen.icon, builtIn: chosen.builtIn),
                  tint: _tintOf(chosen),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: LimitBar(
                    name: categoryName(
                      texts,
                      name: chosen.name,
                      builtIn: chosen.builtIn,
                    ),
                    amount:
                        data
                            .summary(ref.watch(todayProvider))
                            .byCategory[chosen.id] ??
                        0,
                    limit: limit,
                    tint: _tintOf(chosen),
                    format: format,
                  ),
                ),
              ],
            ),
          AmountField(
            controller: _amount,
            format: format,
            label: '${texts.budgetLimit} (${format.currency})',
            autofocus: true,
            onChanged: (_) => setState(() {}),
          ),
          if (data.limits.containsKey(widget.categoryId))
            Center(
              child: LinkButton(
                texts.budgetRemove,
                onPressed: isSaving ? null : () => saveOnce(() => _save(null)),
              ),
            ),
          saveError,
        ],
      ),
    );
  }
}
