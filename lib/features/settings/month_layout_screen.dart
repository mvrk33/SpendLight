import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/layout_prefs.dart';
import '../../l10n/app_localizations.dart';
import '../../state/layout.dart';
import '../../state/providers.dart';
import '../../ui/move_handle.dart';
import '../../ui/sheet.dart';
import 'arranging.dart';
import 'tabs_screen.dart';

/// What the Month screen shows below what is left to spend.
class MonthLayoutScreen extends ConsumerStatefulWidget {
  const MonthLayoutScreen({super.key});

  @override
  ConsumerState<MonthLayoutScreen> createState() => _MonthLayoutScreenState();
}

class _MonthLayoutScreenState extends ConsumerState<MonthLayoutScreen> {
  String? _moved;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final layout = ref.watch(monthLayoutProvider).value ?? const MonthLayout();
    final store = ref.read(settingsStoreProvider);
    (String, String) words(MonthSection section) => switch (section) {
      MonthSection.goals => (texts.sectionGoals, texts.sectionGoalsHint),
      MonthSection.bills => (texts.fixedExpenses, texts.sectionBillsHint),
      MonthSection.limits => (texts.sectionLimits, texts.sectionLimitsHint),
      MonthSection.spending => (texts.spending, texts.sectionSpendingHint),
    };

    Future<void> change(MonthLayout layout) {
      // It would no longer be true.
      if (mounted) setState(() => _moved = null);
      return store.changeMonthLayout((_) => layout);
    }

    void move(int from, int to) {
      final section = layout.order[from];
      store.changeMonthLayout((now) => now.moved(section, to));
      setState(
        () => _moved = texts.movedTo(
          words(section).$1,
          to + 1,
          layout.order.length,
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(texts.monthLayout)),
      body: CustomScrollView(
        slivers: [
          SliverList.list(
            children: [
              MovedNote(_moved),
              ArrangeRow(
                name: texts.sectionTop,
                hint: texts.sectionTopHint,
                controls: const [],
              ),
              const Divider(),
            ],
          ),
          SliverReorderableList(
            itemCount: layout.order.length,
            onReorderItem: move,
            itemBuilder: (context, index) {
              final section = layout.order[index];
              final (name, hint) = words(section);
              return Material(
                key: ValueKey(section),
                child: ArrangeRow(
                  name: name,
                  hint: hint,
                  controls: [
                    Semantics(
                      label: name,
                      child: Switch(
                        value: !layout.hidden.contains(section),
                        onChanged: (isShown) => store.changeMonthLayout(
                          (now) => now.showing(section, isShown: isShown),
                        ),
                      ),
                    ),
                    MoveHandle(
                      index: index,
                      count: layout.order.length,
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
              const SizedBox(height: 8),
              UsualLayoutButton(
                onPressed: layout == const MonthLayout()
                    ? null
                    : () {
                        final before = layout;
                        change(const MonthLayout());
                        showUndo(
                          ScaffoldMessenger.of(context),
                          texts,
                          texts.layoutReset,
                          () => change(before),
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
