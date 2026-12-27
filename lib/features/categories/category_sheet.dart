import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../ui/buttons.dart';
import '../../ui/category_look.dart';
import '../../ui/choice_field.dart';
import '../../ui/icons.dart';
import '../../ui/money_tint.dart';
import '../../ui/palette.dart';
import '../../ui/segments.dart';
import '../../ui/sheet.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';

class CategorySheet extends ConsumerStatefulWidget {
  const CategorySheet({this.categoryId, super.key});

  final String? categoryId;

  @override
  ConsumerState<CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends ConsumerState<CategorySheet> with SavesOnce {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  CategoryRow? _category;
  var _others = <CategoryRow>[];
  var _uses = 0;
  var _bucket = Bucket.need;
  var _icon = 'other';
  String? _moveTo;
  var _isReady = false;
  var _isDeleting = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isReady) _load();
  }

  Future<void> _load() async {
    final texts = Texts.of(context);
    final all = await ref.read(categoryStoreProvider).all();
    final id = widget.categoryId;
    final uses = id == null
        ? 0
        : await ref.read(categoryStoreProvider).uses(id);
    if (!mounted || _isReady) return;
    final category = all.where((c) => c.id == id).firstOrNull;
    if (id != null && category == null) {
      closeSheet(context);
      return;
    }
    setState(() {
      _isReady = true;
      _uses = uses;
      _others = [
        for (final c in all)
          if (c.id != id && c.archivedAt == null) c,
      ];
      if (category != null) {
        _category = category;
        _name.text = categoryName(
          texts,
          name: category.name,
          builtIn: category.builtIn,
        );
        _bucket = category.bucket;
        _icon = category.icon ?? category.builtIn ?? 'other';
      }
    });
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final store = ref.read(categoryStoreProvider);
    final name = _name.text.trim();
    final category = _category;
    if (category == null) {
      await store.add(name: name, bucket: _bucket, icon: _icon);
      return;
    }
    final builtIn = category.builtIn;
    // An untouched built-in name keeps following the app's language.
    final isOwnName =
        builtIn == null ||
        name != categoryName(Texts.of(context), builtIn: builtIn);
    await store.update(
      category.id,
      name: isOwnName ? name : null,
      bucket: _bucket,
      icon: _icon == builtIn ? null : _icon,
    );
  }

  Future<void> _delete(CategoryRow category) => ref
      .read(categoryStoreProvider)
      .delete(category.id, moveTo: _moveTo ?? _others.first.id);

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    if (!_isReady) return const SizedBox(height: 200);
    final category = _category;
    return _isDeleting
        ? SheetBody(
            title: texts.deleteNamed(
              categoryName(
                texts,
                name: category!.name,
                builtIn: category.builtIn,
              ),
            ),
            button: FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 8,
                ),
                backgroundColor: Palette.of(context).over,
                foregroundColor: Palette.of(context).background,
              ),
              onPressed: isSaving
                  ? null
                  : () => saveOnce(() => _delete(category)),
              child: Text(texts.deleteCategory, textAlign: TextAlign.center),
            ),
            children: _deleting(texts),
          )
        : Form(
            key: _form,
            child: SheetBody(
              title: category == null ? texts.addCategory : texts.editCategory,
              button: MainButton(
                texts.save,
                onPressed: isSaving
                    ? null
                    : () {
                        if (_form.currentState!.validate()) saveOnce(_save);
                      },
              ),
              children: _editing(texts),
            ),
          );
  }

  List<Widget> _deleting(Texts texts) => [
    if (_uses > 0) ...[
      Text(texts.categoryInUse(_uses), style: TextStyles.of(context).body),
      ChoiceField<String>(
        label: texts.category,
        chosen: _moveTo ?? _others.first.id,
        choices: [
          for (final c in _others)
            (
              c.id,
              Row(
                spacing: 12,
                children: [
                  LineIcon(
                    categoryIcon(icon: c.icon, builtIn: c.builtIn),
                    size: 22,
                    color: categoryTint(
                      bucket: c.bucket,
                      builtIn: c.builtIn,
                    ).ink(Palette.of(context)),
                  ),
                  Expanded(
                    child: Text(
                      categoryName(texts, name: c.name, builtIn: c.builtIn),
                    ),
                  ),
                ],
              ),
            ),
        ],
        onChanged: isSaving ? null : (id) => setState(() => _moveTo = id),
      ),
    ],
    saveError,
    Center(
      child: LinkButton(
        texts.cancel,
        onPressed: isSaving ? null : () => setState(() => _isDeleting = false),
      ),
    ),
  ];

  List<Widget> _editing(Texts texts) {
    final styles = TextStyles.of(context);
    final category = _category;
    final isArchived = category?.archivedAt != null;
    final isLast = _others.isEmpty && !isArchived;
    final tint = categoryTint(bucket: _bucket, builtIn: category?.builtIn);
    return [
      Row(
        spacing: 12,
        children: [
          // As it will stand in the grid.
          IconTile.category(
            categoryIcons[_icon] ?? AppIcon.dots,
            tint: tint,
            size: 56,
          ),
          Expanded(
            child: TextFormField(
              controller: _name,
              autofocus: category == null,
              maxLength: 30,
              // Keyboards learn from what is typed.
              enableIMEPersonalizedLearning: false,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: texts.name,
                counterText: '',
              ),
              validator: (text) =>
                  (text ?? '').trim().isEmpty ? texts.nameMissing : null,
            ),
          ),
        ],
      ),
      if (!unsortedCategories.contains(category?.builtIn))
        Segments(
          values: {Bucket.need: texts.need, Bucket.want: texts.want},
          chosen: _bucket,
          tintOf: (bucket) => categoryTint(bucket: bucket),
          onChanged: (bucket) => setState(() => _bucket = bucket),
        ),
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Semantics(
          header: true,
          child: Text(texts.icon, style: styles.group),
        ),
      ),
      _Icons(
        chosen: _icon,
        tint: tint,
        onChanged: (icon) => setState(() => _icon = icon),
      ),
      if (isLast && category != null)
        Text(texts.lastCategory, style: styles.bodySoft)
      else if (category != null)
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            LinkButton(
              isArchived ? texts.unarchive : texts.archive,
              onPressed: isSaving
                  ? null
                  : () => saveOnce(
                      () => ref
                          .read(categoryStoreProvider)
                          .setArchived(category.id, isArchived: !isArchived),
                    ),
            ),
            if (_others.isNotEmpty)
              LinkButton(
                texts.deleteCategory,
                color: Palette.of(context).over,
                onPressed: () => setState(() => _isDeleting = true),
              ),
          ],
        ),
      saveError,
    ];
  }
}

/// All pictures a category can have, in even columns.
class _Icons extends StatelessWidget {
  const _Icons({
    required this.chosen,
    required this.tint,
    required this.onChanged,
  });

  final String chosen;
  final MoneyTint tint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final palette = Palette.of(context);
    return LayoutBuilder(
      builder: (context, size) {
        final columns = (size.maxWidth / 50).floor().clamp(4, 10);
        return Wrap(
          runSpacing: 4,
          children: [
            for (final MapEntry(:key, :value) in categoryIcons.entries)
              SizedBox(
                width: size.maxWidth / columns - 0.01,
                child: Center(
                  child: IconButton(
                    isSelected: key == chosen,
                    onPressed: () => onChanged(key),
                    tooltip: '${texts.icon}: ${iconName(texts, key)}',
                    style: IconButton.styleFrom(
                      fixedSize: const Size.square(48),
                      foregroundColor: key == chosen
                          ? tint.ink(palette)
                          : palette.muted,
                      backgroundColor: key == chosen
                          ? tint.tile(palette)
                          : Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Radii.categoryTile),
                        side: BorderSide(
                          width: 1.5,
                          color: key == chosen
                              ? tint.ink(palette)
                              : Colors.transparent,
                        ),
                      ),
                    ),
                    icon: LineIcon(value),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
