import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../ui/category_look.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final all = ref.watch(allCategoriesProvider).value ?? const [];
    final used = [
      for (final c in all)
        if (c.archivedAt == null) c,
    ];
    final archived = [
      for (final c in all)
        if (c.archivedAt != null) c,
    ];

    void move(int from, int to) {
      final ids = [for (final c in used) c.id];
      ids.insert(to, ids.removeAt(from));
      ref.read(categoryStoreProvider).reorder([
        ...ids,
        for (final c in archived) c.id,
      ]);
    }

    Widget tile(CategoryRow category, {Widget? trailing}) => ListTile(
      key: ValueKey(category.id),
      onTap: () => context.push('/categories/item/${category.id}'),
      contentPadding: const EdgeInsets.only(left: 16, right: 4),
      leading: Icon(
        categoryIcon(icon: category.icon, builtIn: category.builtIn),
      ),
      title: Text(
        categoryName(texts, name: category.name, builtIn: category.builtIn),
        style: styles.bodyLarge,
      ),
      subtitle: Text(
        unsortedCategories.contains(category.builtIn)
            ? texts.notSorted
            : category.bucket == Bucket.need
            ? texts.need
            : texts.want,
        style: styles.labelMedium,
      ),
      trailing: trailing,
    );

    return Scaffold(
      appBar: AppBar(title: Text(texts.categories)),
      body: CustomScrollView(
        slivers: [
          SliverReorderableList(
            itemCount: used.length,
            onReorderItem: move,
            itemBuilder: (context, index) => Material(
              key: ValueKey(used[index].id),
              child: tile(
                used[index],
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Dragging is not possible for everyone.
                    PopupMenuButton<int>(
                      onSelected: (to) => move(index, to),
                      itemBuilder: (context) => [
                        if (index > 0)
                          PopupMenuItem(
                            value: index - 1,
                            child: Text(texts.moveUp),
                          ),
                        if (index < used.length - 1)
                          PopupMenuItem(
                            value: index + 1,
                            child: Text(texts.moveDown),
                          ),
                      ],
                    ),
                    ExcludeSemantics(
                      child: ReorderableDragStartListener(
                        index: index,
                        child: const SizedBox.square(
                          dimension: 48,
                          child: Icon(Icons.drag_handle),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton(
                onPressed: () => context.push('/categories/new'),
                child: Text(texts.addCategory),
              ),
            ),
          ),
          if (archived.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(texts.archived, style: styles.titleMedium),
                    Text(texts.archivedNote, style: styles.bodyMedium),
                  ],
                ),
              ),
            ),
            SliverList.list(children: [for (final c in archived) tile(c)]),
          ],
        ],
      ),
    );
  }
}
