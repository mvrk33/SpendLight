import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/layout_prefs.dart';
import '../../l10n/app_localizations.dart';
import '../../state/layout.dart';
import '../../state/providers.dart';
import '../../ui/cards.dart';
import '../../ui/hero_page.dart';
import '../../ui/large_text.dart';
import '../../ui/move_handle.dart';
import '../../ui/palette.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';
import 'arranging.dart';
import 'small_phone.dart';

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
      MonthSection.festivals => (
        texts.sectionFestivals,
        texts.sectionFestivalsHint,
      ),
      MonthSection.bills => (texts.comingUp, texts.sectionBillsHint),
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

    return HeroPage(
      title: texts.monthLayout,
      space: 24,
      hero: _Preview(layout: layout, moved: _moved, page: Palette.of(context)),
      slivers: [
        const SliverToBoxAdapter(child: SizedBox(height: 18)),
        SliverGroupedList(
          count: layout.order.length,
          onMove: move,
          lineStart: 18,
          itemBuilder: (context, index) {
            final section = layout.order[index];
            final (name, hint) = words(section);
            return ArrangeRow(
              key: ValueKey(section),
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
                  isOne: true,
                ),
              ],
            );
          },
        ),
        SliverToBoxAdapter(
          child: UsualLayoutButton(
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
        ),
      ],
    );
  }
}

/// The screen as it will be, and what cannot be changed about it.
class _Preview extends StatelessWidget {
  const _Preview({
    required this.layout,
    required this.moved,
    required this.page,
  });

  final MonthLayout layout;
  final String? moved;

  /// The colours of the pages. Those of this hero are always dark.
  final Palette page;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    const width = 120.0;
    final phone = Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(SmallPhone.cornerFor(width) + 4),
        border: Border.all(color: Palette.of(context).line, width: 2),
      ),
      child: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 250),
        child: SmallPhone(
          key: ValueKey(layout),
          palette: page,
          width: width,
          sections: layout.shown,
          isFolded: true,
        ),
      ),
    );
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(texts.sectionTop, style: TextStyles.of(context).section),
        const SizedBox(height: 6),
        MovedNote(moved, usual: texts.sectionTopHint),
      ],
    );
    final styles = TextStyles.of(context);
    final longest = math.max(
      widthOfLongestWord(context, texts.sectionTop, styles.section),
      widthOfLongestWord(
        context,
        moved ?? texts.sectionTopHint,
        styles.bodySoft,
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
      // Beside the phone, its frame and the gap, unless that breaks a word.
      child:
          hasLargeText(context) ||
              longest > MediaQuery.widthOf(context) - width - 108
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [phone, const SizedBox(height: 14), words],
            )
          : Row(
              children: [
                phone,
                const SizedBox(width: 20),
                Expanded(child: words),
              ],
            ),
    );
  }
}
