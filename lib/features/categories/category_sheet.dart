import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../ui/category_look.dart';
import '../../ui/icons.dart';
import '../../ui/palette.dart';
import '../../ui/sheet.dart';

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
    final styles = Theme.of(context).textTheme;
    final palette = Palette.of(context);
    if (!_isReady) return const SizedBox(height: 200);
    final category = _category;
    final isArchived = category?.archivedAt != null;
    final isLast = _others.isEmpty && !isArchived;

    return Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            SheetTitle(
              category == null ? texts.addCategory : texts.editCategory,
            ),
            if (_isDeleting) ...[
              if (_uses > 0)
                DropdownButtonFormField<String>(
                  initialValue: _moveTo ?? _others.first.id,
                  isExpanded: true,
                  style: Theme.of(context).textTheme.bodyLarge,
                  decoration: InputDecoration(
                    labelText: texts.categoryInUse(_uses),
                    labelStyle: styles.bodyLarge,
                  ),
                  items: [
                    for (final c in _others)
                      DropdownMenuItem(
                        value: c.id,
                        child: Text(
                          categoryName(texts, name: c.name, builtIn: c.builtIn),
                        ),
                      ),
                  ],
                  onChanged: (id) => _moveTo = id,
                ),
              saveError,
              FilledButton(
                onPressed: isSaving
                    ? null
                    : () => saveOnce(() => _delete(category!)),
                child: Text(texts.deleteCategory),
              ),
              TextButton(
                onPressed: () => setState(() => _isDeleting = false),
                child: Text(texts.cancel),
              ),
            ] else ...[
              TextFormField(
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
              if (!unsortedCategories.contains(category?.builtIn))
                SegmentedButton<Bucket>(
                  showSelectedIcon: false,
                  // Not in the accent, which could look like the colour of the
                  // other group.
                  style: SegmentedButton.styleFrom(
                    selectedBackgroundColor: palette.ink,
                    selectedForegroundColor: palette.background,
                  ),
                  segments: [
                    ButtonSegment(value: Bucket.need, label: Text(texts.need)),
                    ButtonSegment(value: Bucket.want, label: Text(texts.want)),
                  ],
                  selected: {_bucket},
                  onSelectionChanged: (chosen) =>
                      setState(() => _bucket = chosen.single),
                ),
              Text(texts.icon, style: styles.titleMedium),
              Wrap(
                children: [
                  for (final MapEntry(:key, :value) in categoryIcons.entries)
                    IconButton(
                      isSelected: key == _icon,
                      onPressed: () => setState(() => _icon = key),
                      style: IconButton.styleFrom(
                        side: BorderSide(
                          width: 1.5,
                          color: key == _icon
                              ? palette.accent
                              : Colors.transparent,
                        ),
                      ),
                      icon: LineIcon(value),
                      tooltip: '${texts.icon}: ${iconName(texts, key)}',
                    ),
                ],
              ),
              saveError,
              FilledButton(
                onPressed: isSaving
                    ? null
                    : () {
                        if (_form.currentState!.validate()) saveOnce(_save);
                      },
                child: Text(texts.save),
              ),
              if (isLast && category != null)
                Text(texts.lastCategory, style: styles.bodyMedium)
              else if (category != null) ...[
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => saveOnce(
                          () => ref
                              .read(categoryStoreProvider)
                              .setArchived(
                                category.id,
                                isArchived: !isArchived,
                              ),
                        ),
                  child: Text(isArchived ? texts.unarchive : texts.archive),
                ),
                if (_others.isNotEmpty)
                  TextButton(
                    onPressed: () => setState(() => _isDeleting = true),
                    child: Text(texts.deleteCategory),
                  ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
