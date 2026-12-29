import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../domain/layout_prefs.dart';
import '../../l10n/app_localizations.dart';
import '../../state/layout.dart';
import '../../state/providers.dart';
import '../../ui/cards.dart';
import '../../ui/category_look.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/list_row.dart';
import '../../ui/palette.dart';
import '../../ui/section_header.dart';
import '../../ui/sheet.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';
import 'arranging.dart';
import '../../ui/balanced_text.dart';

/// How the page for a new expense looks and saves.
class QuickEntryScreen extends ConsumerWidget {
  const QuickEntryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final prefs = ref.watch(quickEntryProvider).value ?? const QuickEntry();
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final store = ref.read(settingsStoreProvider);
    // Upright, whichever way the phone is held now.
    final width = categoriesWidth(MediaQuery.sizeOf(context).shortestSide);
    final most = mostColumns(
      width: width,
      scale: MediaQuery.textScalerOf(context).scale(13) / 13,
    );
    final columns = prefs.columns.clamp(2, most);

    void change(QuickEntry Function(QuickEntry now) change) =>
        store.changeQuickEntry(change);

    Widget choice(
      String name, {
      required bool isChosen,
      required VoidCallback onTap,
    }) => Semantics(
      inMutuallyExclusiveGroup: true,
      selected: isChosen,
      child: ListRow(
        title: name,
        minHeight: 50,
        padding: const EdgeInsetsDirectional.only(start: 17, end: 15),
        trailing: SizedBox(
          width: 22,
          child: isChosen
              ? LineIcon(
                  AppIcon.check,
                  size: 22,
                  color: Palette.of(context).link,
                )
              : null,
        ),
        onTap: onTap,
      ),
    );
    Widget saving(String name, {required bool hasButton}) => choice(
      name,
      isChosen: prefs.hasSaveButton == hasButton,
      onTap: () => change((now) => now.change(hasSaveButton: hasButton)),
    );
    Widget typing(String name, {required bool hasKeys}) => choice(
      name,
      isChosen: prefs.hasKeys == hasKeys,
      onTap: () => change((now) => now.change(hasKeys: hasKeys)),
    );

    return HeroPage(
      title: texts.quickEntry,
      space: 26,
      hero: _Preview(
        prefs: prefs,
        columns: columns,
        categories: categories,
        page: Palette.of(context),
      ),
      slivers: [
        SliverList.list(
          children: [
            GroupTitle(texts.add),
            GroupedList(
              lineStart: 17,
              children: [
                typing(texts.typeLine, hasKeys: false),
                typing(texts.numberKeys, hasKeys: true),
              ],
            ),
            GroupTitle(texts.quickEntrySaving),
            GroupedList(
              lineStart: 17,
              children: [
                saving(texts.quickEntryTap, hasButton: false),
                saving(texts.quickEntryButton, hasButton: true),
              ],
            ),
            GroupTitle(texts.categories),
            GroupedList(
              lineStart: 17,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(17, 13, 17, 13),
                  child: most < 3
                      ? Text(texts.quickEntryTwoFit, style: styles.label)
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 9,
                          children: [
                            Text(
                              texts.quickEntryColumns,
                              style: styles.settingTitle,
                            ),
                            _Columns(
                              most: most,
                              chosen: columns,
                              onChosen: (count) =>
                                  change((now) => now.change(columns: count)),
                            ),
                          ],
                        ),
                ),
                SettingRow(
                  icon: AppIcon.grid,
                  title: texts.quickEntryOrder,
                  onTap: () => context.push('/categories'),
                ),
              ],
            ),
            GroupTitle(texts.quickEntryFields),
            GroupedList(
              lineStart: GroupedList.settingLine,
              children: [
                SwitchRow(
                  icon: AppIcon.calendar,
                  title: texts.date,
                  isOn: prefs.hasDate,
                  onChanged: (on) => change((now) => now.change(hasDate: on)),
                ),
                SwitchRow(
                  icon: AppIcon.pencil,
                  title: texts.note,
                  isOn: prefs.hasNote,
                  onChanged: (on) => change((now) => now.change(hasNote: on)),
                ),
                SwitchRow(
                  icon: AppIcon.flag,
                  title: texts.payFromGoal,
                  isOn: prefs.hasGoal,
                  onChanged: (on) => change((now) => now.change(hasGoal: on)),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 9, 24, 0),
              child: Balanced(
                child: Text(
                  texts.quickEntryFieldsHint,
                  style: styles.rowDetail,
                ),
              ),
            ),
            GroupTitle(texts.quickEntryHand),
            GroupedList(
              children: [
                SwitchRow(
                  icon: AppIcon.backspace,
                  title: texts.leftHanded,
                  details: texts.leftHandedHint,
                  isOn: prefs.isLeftHanded,
                  onChanged: (on) =>
                      change((now) => now.change(isLeftHanded: on)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            UsualLayoutButton(
              onPressed: prefs == const QuickEntry()
                  ? null
                  : () {
                      final before = prefs;
                      change((_) => const QuickEntry());
                      showUndo(
                        ScaffoldMessenger.of(context),
                        texts,
                        texts.layoutReset,
                        () => store.changeQuickEntry((_) => before),
                      );
                    },
            ),
          ],
        ),
      ],
    );
  }
}

/// How many categories stand side by side.
class _Columns extends StatelessWidget {
  const _Columns({
    required this.most,
    required this.chosen,
    required this.onChosen,
  });

  final int most;
  final int chosen;
  final ValueChanged<int> onChosen;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final palette = Palette.of(context);
    final styles = TextStyles.of(context);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 150);
    return Material(
      color: palette.field,
      shape: Radii.buttonShape,
      child: Row(
        children: [
          for (final count in QuickEntry.columnChoices)
            if (count <= most)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: count == chosen,
                  inMutuallyExclusiveGroup: true,
                  label: texts.sideBySide(count),
                  child: InkWell(
                    onTap: () => onChosen(count),
                    customBorder: Radii.buttonShape,
                    child: AnimatedContainer(
                      duration: duration,
                      constraints: const BoxConstraints(minHeight: 48),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.all(4),
                      decoration: ShapeDecoration(
                        color: palette.chosen.withValues(
                          alpha: count == chosen ? 1 : 0,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: const BorderRadius.all(
                            Radius.circular(Radii.button),
                          ),
                          side: BorderSide(
                            // Leaves the field to be seen around it.
                            color: palette.field.withValues(alpha: 0),
                            width: 4,
                          ),
                        ),
                      ),
                      child: ExcludeSemantics(
                        child: Text(
                          '$count',
                          style: styles.fieldMoney.copyWith(
                            color: count == chosen
                                ? palette.onChosen
                                : palette.muted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

/// The page for a new expense in small, as it looks with these choices.
class _Preview extends StatelessWidget {
  const _Preview({
    required this.prefs,
    required this.columns,
    required this.categories,
    required this.page,
  });

  final QuickEntry prefs;
  final int columns;
  final List<CategoryRow> categories;

  /// The colours of the pages. Those of this hero are always dark.
  final Palette page;

  @override
  Widget build(BuildContext context) {
    final palette = page;
    final isCalm = MediaQuery.disableAnimationsOf(context);

    Widget bar({required double height, double radius = 7, Color? color}) =>
        DecoratedBox(
          decoration: BoxDecoration(
            color: color ?? palette.field,
            borderRadius: BorderRadius.circular(radius),
          ),
          child: SizedBox(height: height, width: double.infinity),
        );

    // The likely ones below the line do not follow the number of columns.
    final columns = prefs.hasKeys ? this.columns : 4;
    final shown = categories.take(columns * 2).toList();
    return ExcludeSemantics(
      child: Center(
        child: Container(
          width: 232,
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          decoration: BoxDecoration(
            color: palette.background,
            borderRadius: BorderRadius.circular(Radii.tile),
            // True black would not be told from the card around it.
            border: palette.isDark ? Border.all(color: palette.edge) : null,
          ),
          child: AnimatedSize(
            duration: isCalm
                ? Duration.zero
                : const Duration(milliseconds: 200),
            alignment: Alignment.topCenter,
            curve: Curves.easeOutCubic,
            child: Column(
              spacing: 8,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: palette.hero.background,
                    borderRadius: BorderRadius.circular(9),
                    border: palette.hero.background == palette.background
                        ? Border.all(color: palette.edge)
                        : null,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    child: Center(
                      child: SizedBox(
                        width: 64,
                        child: bar(height: 12, color: palette.hero.ink),
                      ),
                    ),
                  ),
                ),
                if (!prefs.hasKeys)
                  Container(
                    height: 24,
                    decoration: BoxDecoration(
                      color: palette.card,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: palette.link, width: 1.5),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 9),
                    alignment: AlignmentDirectional.centerStart,
                    child: SizedBox(
                      width: 60,
                      child: bar(height: 7, color: palette.muted),
                    ),
                  )
                else if (prefs.hasDate || prefs.hasNote)
                  Row(
                    spacing: 6,
                    children: [
                      if (prefs.hasDate)
                        Expanded(
                          flex: 3,
                          child: Stack(
                            children: [
                              bar(height: 18, radius: 9),
                              Padding(
                                padding: const EdgeInsets.all(2),
                                child: SizedBox(
                                  width: 34,
                                  child: bar(height: 14, color: palette.chosen),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (prefs.hasNote)
                        Expanded(flex: 2, child: bar(height: 18, radius: 9)),
                    ],
                  ),
                LayoutBuilder(
                  builder: (context, box) {
                    final width = box.maxWidth / columns;
                    final size = math.min(width - 10, 30.0);
                    return Wrap(
                      runSpacing: 6,
                      children: [
                        for (final category in shown)
                          SizedBox(
                            width: width,
                            child: Center(
                              child: _SmallTile(
                                category,
                                size: size,
                                page: page,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                if (prefs.hasKeys)
                  Row(
                    spacing: 5,
                    children: [
                      for (var i = 0; i < 3; i++)
                        Expanded(
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              bar(height: 20),
                              if (i == (prefs.isLeftHanded ? 0 : 2))
                                LineIcon(
                                  AppIcon.backspace,
                                  size: 14,
                                  color: palette.ink,
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                if (prefs.hasSaveButton)
                  bar(height: 20, radius: 10, color: palette.accent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SmallTile extends StatelessWidget {
  const _SmallTile(this.category, {required this.size, required this.page});

  final CategoryRow category;
  final double size;
  final Palette page;

  @override
  Widget build(BuildContext context) {
    final icon = categoryIcon(icon: category.icon, builtIn: category.builtIn);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: page.card,
        borderRadius: BorderRadius.circular(size / 3),
      ),
      child: SizedBox.square(
        dimension: size,
        child: Center(
          child: hasPicture(icon)
              ? IconPicture(icon, size: size * 0.68)
              : LineIcon(
                  icon,
                  size: size * 0.5,
                  color: categoryTint(
                    bucket: category.bucket,
                    builtIn: category.builtIn,
                  ).ink(page),
                ),
        ),
      ),
    );
  }
}
