import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../data/stores/occasion_store.dart';
import '../../l10n/app_localizations.dart';
import '../../state/category_look_of.dart';
import '../../state/occasions.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/buttons.dart';
import '../../ui/category_name.dart';
import '../../ui/choice_field.dart';
import '../../ui/money_text.dart';
import '../../ui/palette.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';
import '../../ui/field_label.dart';

/// Adds one cost to the list of an occasion, or changes it.
class CostSheet extends ConsumerStatefulWidget {
  const CostSheet({required this.occasionId, this.costId, super.key});

  final String occasionId;
  final String? costId;

  @override
  ConsumerState<CostSheet> createState() => _CostSheetState();
}

class _CostSheetState extends ConsumerState<CostSheet> with SavesOnce {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _planned = TextEditingController();
  CostView? _cost;
  String? _categoryId;
  var _isReady = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final view = await ref.read(occasionStoreProvider).one(widget.occasionId);
    if (!mounted) return;
    final id = widget.costId;
    final cost = view?.costs.where((c) => c.id == id).firstOrNull;
    if (view == null || (id != null && cost == null)) {
      return closeSheet(context);
    }
    if (cost != null) {
      _cost = cost;
      _name.text = cost.name;
      if (cost.sum.planned > 0) {
        _planned.text = ref.read(moneyFormatProvider).plain(cost.sum.planned);
      }
      _categoryId = cost.row.categoryId;
    }
    setState(() => _isReady = true);
  }

  @override
  void dispose() {
    _name.dispose();
    _planned.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final format = ref.read(moneyFormatProvider);
    final store = ref.read(occasionStoreProvider);
    final planned = _planned.text.trim().isEmpty
        ? 0
        : format.parse(_planned.text)!;
    if (planned > 0) {
      await ref.read(settingsStoreProvider).setCurrency(format.currency);
    }
    final cost = (
      name: _name.text.trim(),
      categoryId: _categoryId,
      planned: planned,
    );
    switch (_cost) {
      case final old?:
        await store.updateCost(old.id, cost);
      case null:
        await store.addCost(widget.occasionId, cost);
    }
  }

  Future<void> _delete(CostView cost) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(occasionStoreProvider);
    await store.deleteCost(cost.id);
    showUndo(
      messenger,
      texts,
      cost.sum.spent > 0
          ? texts.occasionCostDeleted(cost.name)
          : texts.occasionCostRemoved(cost.name),
      () => store.restoreCost(cost.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final format = ref.watch(moneyFormatProvider);
    final offered = ref.watch(categoriesProvider).value;
    if (!_isReady || offered == null) return const SizedBox(height: 200);
    final cost = _cost;
    final last = cost?.lastTime;
    // Its own stays, also when it is no longer offered.
    final categories = [
      ...offered,
      for (final category
          in ref.watch(allCategoriesProvider).value ?? const <CategoryRow>[])
        if (category.id == _categoryId &&
            !offered.any((c) => c.id == _categoryId))
          category,
    ];

    return Form(
      key: _form,
      child: SheetBody(
        title: cost == null ? texts.occasionCostNew : texts.occasionCostEdit,
        problem: saveError,
        button: MainButton(
          texts.save,
          onPressed: isSaving
              ? null
              : () {
                  if (isComplete(_form)) saveOnce(_save);
                },
        ),
        children: [
          TextFormField(
            controller: _name,
            autofocus: cost == null,
            maxLength: 40,
            // Keyboards learn from what is typed.
            enableIMEPersonalizedLearning: false,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              label: FieldLabel(texts.name),
              counterText: '',
            ),
            autovalidateMode: AutovalidateMode.onUserInteractionIfError,
            validator: (text) =>
                (text ?? '').trim().isEmpty ? texts.nameMissing : null,
          ),
          AmountField(
            controller: _planned,
            format: format,
            label: texts.plannedAmount,
            isOptional: true,
          ),
          if (last != null)
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: MoneyText(
                    texts.occasionCostLastPaid(format(last)),
                    strong: [format(last)],
                    style: styles.bodySoft,
                  ),
                ),
                LinkButton(
                  texts.occasionCostUseLast,
                  onPressed: () => _planned.text = format.plain(last),
                ),
              ],
            ),
          ChoiceField<String?>(
            label: texts.category,
            chosen: _categoryId,
            choices: [
              (null, Text(texts.noCategory)),
              for (final c in categories) (c.id, CategoryName(c.look)),
            ],
            onChanged: (id) => setState(() => _categoryId = id),
          ),
          if (cost != null && cost.sum.spent > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: MoneyText(
                texts.occasionCostSoFar(format(cost.sum.spent)),
                strong: [format(cost.sum.spent)],
                style: styles.bodySoft,
              ),
            ),
          if (cost != null)
            Center(
              child: LinkButton(
                texts.delete,
                color: Palette.of(context).over,
                onPressed: isSaving
                    ? null
                    : () => saveOnce(() => _delete(cost)),
              ),
            ),
        ],
      ),
    );
  }
}
