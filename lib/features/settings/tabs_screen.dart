import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/layout_prefs.dart';
import '../../l10n/app_localizations.dart';
import '../../state/layout.dart';
import '../../state/providers.dart';
import '../../ui/cards.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/move_handle.dart';
import '../../ui/nav_bar.dart';
import '../../ui/palette.dart';
import '../../ui/section_header.dart';
import '../../ui/sheet.dart';
import '../../ui/surfaces.dart';
import '../../ui/tab_look.dart';
import '../../ui/text_styles.dart';
import 'arranging.dart';

export 'arranging.dart' show UsualLayoutButton;

/// Which pages stand at the bottom of the app.
class TabsScreen extends ConsumerStatefulWidget {
  const TabsScreen({super.key});

  @override
  ConsumerState<TabsScreen> createState() => _TabsScreenState();
}

class _TabsScreenState extends ConsumerState<TabsScreen> {
  String? _moved;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final layout = ref.watch(tabLayoutProvider).value ?? const TabLayout();
    final isLeftHanded =
        ref.watch(quickEntryProvider).value?.isLeftHanded ?? false;
    final store = ref.read(settingsStoreProvider);

    Future<void> change(TabLayout Function(TabLayout) how) {
      // It would no longer be true.
      if (mounted) setState(() => _moved = null);
      return store.changeTabs(how);
    }

    void move(int from, int to) {
      final tab = layout.tabs[from];
      store.changeTabs((now) => now.moved(tab, to));
      setState(
        () => _moved = texts.movedTo(
          tabName(texts, tab),
          to + 1,
          layout.tabs.length,
        ),
      );
    }

    return HeroPage(
      title: texts.tabs,
      space: 22,
      hero: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: _Bar(
              layout: layout,
              isLeftHanded: isLeftHanded,
              theme: Theme.of(context),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 0),
            child: MovedNote(_moved, usual: texts.tabsRoom),
          ),
        ],
      ),
      slivers: [
        SliverToBoxAdapter(child: GroupTitle(texts.tabsShown)),
        SliverGroupedList(
          count: layout.tabs.length,
          onMove: move,
          top: ArrangeRow(
            name: texts.tabMonth,
            hint: texts.tabsMonthHint,
            icon: AppIcon.gauge,
          ),
          itemBuilder: (context, index) {
            final tab = layout.tabs[index];
            final name = tabName(texts, tab);
            return ArrangeRow(
              key: ValueKey(tab),
              name: name,
              hint: tab == AppTab.bills ? texts.tabsBillsHint : null,
              icon: tabIcon(tab),
              controls: [
                _RoundButton(
                  AppIcon.minus,
                  label: texts.tabsRemove(name),
                  onPressed: () => change((now) => now.without(tab)),
                ),
                MoveHandle(
                  index: index,
                  count: layout.tabs.length,
                  onMove: move,
                  name: name,
                  isOne: true,
                ),
              ],
            );
          },
        ),
        SliverList.list(
          children: [
            GroupTitle(texts.tabsOthers),
            GroupedList(
              children: [
                for (final tab in layout.others)
                  ArrangeRow(
                    key: ValueKey(tab),
                    name: tabName(texts, tab),
                    hint: tab == AppTab.bills ? texts.tabsBillsHint : null,
                    icon: tabIcon(tab),
                    controls: [
                      _RoundButton(
                        AppIcon.plus,
                        label: texts.tabsAdd(tabName(texts, tab)),
                        onPressed: layout.isFull
                            ? null
                            : () => change((now) => now.withTab(tab)),
                      ),
                    ],
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 2),
              child: Text(
                layout.isFull ? texts.tabsFull : texts.tabsOthersHint,
                style: TextStyles.of(context).rowDetail,
              ),
            ),
            UsualLayoutButton(
              onPressed: layout == const TabLayout()
                  ? null
                  : () {
                      final before = layout;
                      change((_) => const TabLayout());
                      showUndo(
                        ScaffoldMessenger.of(context),
                        texts,
                        texts.layoutReset,
                        () => change((_) => before),
                      );
                    },
            ),
          ],
        ),
      ],
    );
  }
}

/// Takes a page out of the bar or puts one in.
class _RoundButton extends StatelessWidget {
  const _RoundButton(this.icon, {required this.label, required this.onPressed});

  final AppIcon icon;
  final String label;

  /// Null while the bar is full.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return IconButton(
      onPressed: onPressed,
      tooltip: label,
      icon: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: onPressed == null ? palette.field : palette.tonal,
          shape: BoxShape.circle,
        ),
        child: LineIcon(
          icon,
          size: 18,
          stroke: 2.2,
          color: onPressed == null ? palette.quiet : palette.ink,
        ),
      ),
    );
  }
}

/// The lower end of a phone with the bar as it will be, only to look at.
class _Bar extends StatelessWidget {
  const _Bar({
    required this.layout,
    required this.isLeftHanded,
    required this.theme,
  });

  final TabLayout layout;
  final bool isLeftHanded;

  /// Of the pages, not of the hero this stands in.
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final line = Palette.of(context).line;
    final screen = math.min(MediaQuery.widthOf(context), 480.0);
    const corner = BorderRadius.all(Radius.circular(Radii.card));
    return ExcludeSemantics(
      child: ExcludeFocus(
        child: IgnorePointer(
          child: Theme(
            data: theme,
            child: Builder(
              builder: (context) => DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: corner,
                  border: Border.all(color: line),
                ),
                child: ClipRRect(
                  borderRadius: corner,
                  child: ColoredBox(
                    color: Palette.of(context).page.last,
                    // The bar keeps clear of the edge of the phone, which is
                    // not here.
                    child: MediaQuery.removePadding(
                      context: context,
                      removeLeft: true,
                      removeRight: true,
                      removeBottom: true,
                      // As wide as on this phone and then a little smaller,
                      // so that the names have the room they will have.
                      child: LayoutBuilder(
                        builder: (context, box) => FittedBox(
                          child: SizedBox(
                            width: math.max(box.maxWidth, screen),
                            child: NavBar(
                              tabs: [
                                (icon: AppIcon.gauge, name: texts.tabMonth),
                                for (final tab in layout.tabs)
                                  (
                                    icon: tabIcon(tab),
                                    name: tabName(texts, tab),
                                  ),
                              ],
                              selected: 0,
                              onSelected: (_) {},
                              onAdd: () {},
                              isLeftHanded: isLeftHanded,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
