import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/category_look.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/list_row.dart';
import '../../ui/money_tint.dart';
import '../../ui/move_handle.dart';
import '../../ui/palette.dart';
import '../../ui/section_header.dart';
import '../../ui/text_styles.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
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

    return HeroPage(
      title: texts.categories,
      space: 22,
      hero: const _Intro(),
      footer: MainButton(
        texts.addCategory,
        height: 56,
        onPressed: () => context.push('/categories/new'),
      ),
      slivers: [
        const SliverToBoxAdapter(child: SizedBox(height: 18)),
        SliverGroupedList(
          count: used.length,
          onMove: move,
          itemBuilder: (context, index) => _CategoryTile(
            used[index],
            key: ValueKey(used[index].id),
            trailing: MoveHandle(
              isSaid: true,
              isOne: true,
              index: index,
              count: used.length,
              onMove: move,
              name: categoryName(
                texts,
                name: used[index].name,
                builtIn: used[index].builtIn,
              ),
            ),
          ),
        ),
        if (archived.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                SectionHeader(title: texts.archived),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 0, 22, 10),
                  child: Text(
                    texts.archivedNote,
                    style: TextStyles.of(context).rowDetail,
                  ),
                ),
              ],
            ),
          ),
          SliverGroupedList(
            count: archived.length,
            itemBuilder: (context, index) => _CategoryTile(
              archived[index],
              key: ValueKey(archived[index].id),
              trailing: const RowArrow(),
            ),
          ),
        ],
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile(this.category, {required this.trailing, super.key});

  final CategoryRow category;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final CategoryRow(:name, :builtIn, :bucket) = category;
    final isArchived = category.archivedAt != null;
    return ListRow(
      onTap: () => context.push('/categories/item/${category.id}'),
      leading: IconTile(
        categoryIcon(icon: category.icon, builtIn: builtIn),
        tint: isArchived
            ? MoneyTint.neutral
            : categoryTint(bucket: bucket, builtIn: builtIn),
      ),
      title: categoryName(texts, name: name, builtIn: builtIn),
      details: unsortedCategories.contains(builtIn)
          ? texts.notSorted
          : bucket == Bucket.need
          ? texts.need
          : texts.want,
      isQuiet: isArchived,
      padding: EdgeInsetsDirectional.only(start: 13, end: isArchived ? 13 : 5),
      trailing: trailing,
    );
  }
}

/// What the order is for, and what the two colours mean.
class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 4, 22, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Text(texts.categoriesHint, style: styles.body),
          Wrap(
            spacing: 18,
            runSpacing: 4,
            children: [
              for (final (tint, name) in [
                (MoneyTint.need, texts.need),
                (MoneyTint.want, texts.want),
              ])
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 7,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: tint.shape(Palette.of(context)),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const SizedBox.square(dimension: 12),
                    ),
                    Text(name, style: styles.bodySoft),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
