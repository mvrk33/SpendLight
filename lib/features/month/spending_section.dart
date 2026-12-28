import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../data/stores/ledger_store.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/category_look_of.dart';
import '../../state/providers.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/dates.dart';
import '../../ui/icons.dart';
import '../../ui/list_row.dart';
import '../../ui/log_row.dart';
import '../../ui/section_header.dart';

/// What was logged in the month, the latest first. A sliver.
class SpendingSection extends ConsumerStatefulWidget {
  const SpendingSection({required this.data, required this.isLast, super.key});

  final MonthData data;

  /// When something else follows, a long list is folded.
  final bool isLast;

  @override
  ConsumerState<SpendingSection> createState() => _SpendingSectionState();
}

class _SpendingSectionState extends ConsumerState<SpendingSection> {
  /// Entries shown while something else follows below them.
  static const _few = 10;

  var _isUnfolded = false;

  /// Added while this page was open, and not shown yet.
  final _new = <String>{};

  @override
  void didUpdateWidget(SpendingSection old) {
    super.didUpdateWidget(old);
    if (identical(old.data, widget.data)) return;
    final before = {for (final entry in old.data.entries) entry.id};
    _new.addAll([
      for (final entry in widget.data.entries)
        if (!before.contains(entry.id)) entry.id,
    ]);
    // One that is further down must not open up when it is scrolled to later.
    WidgetsBinding.instance.addPostFrameCallback((_) => _new.clear());
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final entries = widget.data.entries;
    final isFolded = !widget.isLast && !_isUnfolded && entries.length > _few;
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: SectionHeader(
            title: texts.spending,
            action: IconButton(
              onPressed: () => context.push('/activity?search=1'),
              icon: const LineIcon(AppIcon.search),
              tooltip: texts.search,
            ),
            link: texts.seeAll,
            linkLabel: texts.seeAllActivity,
            onLink: () => context.push('/activity'),
          ),
        ),
        if (entries.isEmpty)
          SliverToBoxAdapter(
            child: GroupedList(
              isBare: true,
              children: [
                ListRow(
                  leading: const IconTile(AppIcon.receipt),
                  title: texts.spendingNone,
                  details: texts.spendingNoneHint,
                ),
              ],
            ),
          ),
        SliverGroupedList(
          isBare: true,
          count: isFolded ? _few : entries.length,
          itemBuilder: (context, index) {
            final entry = entries[index];
            return _SlidingIn(
              key: ValueKey(entry.id),
              isNew: _new.remove(entry.id),
              child: _EntryRow(entry: entry, data: widget.data),
            );
          },
        ),
        if (isFolded)
          SliverToBoxAdapter(
            child: Center(
              child: LinkButton(
                texts.showAll(entries.length),
                icon: AppIcon.down,
                onPressed: () => setState(() => _isUnfolded = true),
              ),
            ),
          ),
      ],
    );
  }
}

class _EntryRow extends ConsumerWidget {
  const _EntryRow({required this.entry, required this.data});

  final EntryRow entry;
  final MonthData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final (kind, path) = switch (entry.kind) {
      EntryKind.expense => (LogKind.expense, '/entry/${entry.id}'),
      EntryKind.moneyBack => (LogKind.moneyBack, '/back/${entry.id}'),
      EntryKind.income => (LogKind.income, '/income/${entry.id}'),
    };
    return LogRow(
      kind: kind,
      text: entry.note,
      category: data.categories[entry.categoryId]?.look,
      amount: entry.amount,
      format: ref.watch(moneyFormatProvider),
      day: switch (ref.watch(todayProvider).daysSince(entry.day)) {
        0 => texts.today,
        1 => texts.yesterday,
        _ => shortDate(context, entry.day),
      },
      fromGoal: entry.fromGoal,
      cameBack: data.cameBack[entry.id] ?? 0,
      isShare: data.splitIds.contains(entry.id),
      onTap: () => context.push(path),
    );
  }
}

/// Lets a row that was just added open up its place in the list.
class _SlidingIn extends StatefulWidget {
  const _SlidingIn({required this.isNew, required this.child, super.key});

  final bool isNew;
  final Widget child;

  @override
  State<_SlidingIn> createState() => _SlidingInState();
}

class _SlidingInState extends State<_SlidingIn>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    value: widget.isNew ? 0 : 1,
  );
  late final Animation<double> _size = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.isCompleted) return;
    MediaQuery.disableAnimationsOf(context)
        ? _controller.value = 1
        : _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizeTransition(
    sizeFactor: _size,
    alignment: AlignmentDirectional.topStart,
    child: FadeTransition(opacity: _size, child: widget.child),
  );
}
