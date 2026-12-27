import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/layout_prefs.dart';
import '../../l10n/app_localizations.dart';
import '../../state/layout.dart';
import '../../state/providers.dart';
import '../../ui/icons.dart';
import '../../ui/move_handle.dart';
import '../../ui/sheet.dart';
import '../../ui/tab_look.dart';
import 'arranging.dart';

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
    final styles = Theme.of(context).textTheme;
    final layout = ref.watch(tabLayoutProvider).value ?? const TabLayout();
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

    Widget title(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Semantics(
        header: true,
        child: Text(text, style: styles.titleMedium),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(texts.tabs)),
      body: CustomScrollView(
        slivers: [
          SliverList.list(
            children: [
              title(texts.tabsShown),
              MovedNote(_moved),
              ArrangeRow(
                name: texts.tabMonth,
                hint: texts.tabsMonthHint,
                icon: AppIcon.gauge,
                controls: const [],
              ),
            ],
          ),
          SliverReorderableList(
            itemCount: layout.tabs.length,
            onReorderItem: move,
            itemBuilder: (context, index) {
              final tab = layout.tabs[index];
              final name = tabName(texts, tab);
              return Material(
                key: ValueKey(tab),
                child: ArrangeRow(
                  name: name,
                  hint: tab == AppTab.bills ? texts.tabsBillsHint : null,
                  icon: tabIcon(tab),
                  controls: [
                    IconButton(
                      onPressed: () => change((now) => now.without(tab)),
                      icon: const Icon(Icons.remove_circle_outline),
                      tooltip: texts.tabsRemove(name),
                    ),
                    MoveHandle(
                      index: index,
                      count: layout.tabs.length,
                      onMove: move,
                      name: name,
                    ),
                  ],
                ),
              );
            },
          ),
          SliverList.list(
            children: [
              const Divider(height: 24),
              title(texts.tabsOthers),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  layout.isFull ? texts.tabsFull : texts.tabsOthersHint,
                  style: styles.bodyMedium,
                ),
              ),
              for (final tab in layout.others)
                ArrangeRow(
                  name: tabName(texts, tab),
                  hint: tab == AppTab.bills ? texts.tabsBillsHint : null,
                  icon: tabIcon(tab),
                  controls: [
                    IconButton(
                      onPressed: layout.isFull
                          ? null
                          : () => change((now) => now.withTab(tab)),
                      icon: const Icon(Icons.add_circle_outline),
                      tooltip: texts.tabsAdd(tabName(texts, tab)),
                    ),
                  ],
                ),
              const SizedBox(height: 8),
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
              const SizedBox(height: 24),
            ],
          ),
        ],
      ),
    );
  }
}

class UsualLayoutButton extends StatelessWidget {
  const UsualLayoutButton({required this.onPressed, super.key});

  /// Null when nothing was changed.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: TextButton(
        onPressed: onPressed,
        child: Text(Texts.of(context).layoutUsual),
      ),
    ),
  );
}
