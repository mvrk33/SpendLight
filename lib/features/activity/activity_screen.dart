import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../data/stores/activity_store.dart';
import '../../domain/calendar.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/category_look_of.dart';
import '../../state/layout.dart';
import '../../state/providers.dart';
import '../../state/search.dart';
import '../../state/suggestion_texts.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/charts/chart_parts.dart' show Lettering;
import '../../ui/dates.dart';
import '../../ui/empty_state.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/log_row.dart';
import '../../ui/money_format.dart';
import '../../ui/money_text.dart';
import '../../ui/section_header.dart';
import '../../ui/text_styles.dart';
import 'search_field.dart';

/// Everything that happened, from every month, newest first, and a search
/// through it. It shows no totals: those are a matter of months.
class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({this.isSearching = false, super.key});

  /// Opens with the keyboard ready to search.
  final bool isSearching;

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
  static const _atFirst = 100;

  /// Long enough not to search for every letter.
  static const _pause = Duration(milliseconds: 200);

  final _text = TextEditingController();
  final _focus = FocusNode();
  final _scroll = ScrollController();
  Timer? _wait;

  /// What is searched for. Empty while the whole list is shown.
  var _asked = '';
  var _limit = _atFirst;

  /// The latest answer. It stays until the next one is there, so that the page
  /// never blinks while someone types.
  ({String text, ActivityFound found})? _answer;

  @override
  void dispose() {
    _wait?.cancel();
    _text.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onTyped(String text) {
    _wait?.cancel();
    if (text.trim().isEmpty) {
      _search('');
    } else {
      _wait = Timer(_pause, () => _search(text));
    }
  }

  void _search(String text) {
    _wait?.cancel();
    final asked = text.trim();
    if (asked == _asked) return;
    setState(() {
      _asked = asked;
      _limit = _atFirst;
      if (asked.isEmpty) _answer = null;
    });
  }

  void _clear() {
    _text.clear();
    _search('');
    _focus.requestFocus();
  }

  Future<void> _backToField() async {
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(0);
    } else {
      await _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
      );
    }
    if (mounted) _focus.requestFocus();
  }

  /// Asks for more once the end is near. Only once for each list, however many
  /// rows ask.
  void _askForMore(int shown) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ref.read(activityLimitProvider) == shown) {
        ref.read(activityLimitProvider.notifier).more();
      }
    });
  }

  /// The same for what was found. Its rows cannot ask themselves: the first one
  /// of every month is built at once, however far down it is.
  bool _onMetrics(ScrollMetrics metrics) {
    if (metrics.axis == Axis.vertical &&
        metrics.extentAfter < metrics.viewportDimension &&
        _answer?.found.rows.length == _limit) {
      setState(() => _limit += 200);
    }
    return false;
  }

  bool _onStart(ScrollStartNotification start) {
    // The keyboard covers what the finger is looking for.
    if (start.dragDetails != null && start.metrics.axis == Axis.vertical) {
      _focus.unfocus();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    // Also kept while searching, to be there at once afterwards.
    final log = ref.watch(activityProvider);
    final logLimit = ref.watch(activityLimitProvider);
    if (_asked.isNotEmpty) {
      final found = ref
          .watch(activitySearchProvider((text: _asked, limit: _limit)))
          .value;
      if (found != null) _answer = (text: _asked, found: found);
    }
    final answer = _answer;
    final calendar = ref.watch(calendarProvider).value;
    // Without the categories every expense would say for a moment that it has
    // none.
    final categories = ref.watch(allCategoriesProvider);
    final isReady =
        calendar != null && (categories.hasValue || categories.hasError);
    final rows = isReady ? answer?.found.rows ?? log : null;
    final hasNothing = answer == null && (rows?.isEmpty ?? false);
    final isEmptyAnswer = answer?.found.count == 0;

    return NotificationListener<Notification>(
      onNotification: (event) => switch (event) {
        ScrollUpdateNotification() => _onMetrics(event.metrics),
        // For an answer that does not fill the screen.
        ScrollMetricsNotification() => _onMetrics(event.metrics),
        ScrollStartNotification() => _onStart(event),
        _ => false,
      },
      child: HeroPage(
        title: texts.tabActivity,
        controller: _scroll,
        actions: [if (!hasNothing) _SearchAgain(onPressed: _backToField)],
        space: 18,
        hero: hasNothing
            ? null
            : _Search(
                field: SearchField(
                  controller: _text,
                  focus: _focus,
                  opensKeyboard: widget.isSearching,
                  onTyped: _onTyped,
                  onDone: _search,
                  onClear: _clear,
                ),
                isSearching: _asked.isNotEmpty,
                onOften: (often) {
                  _focus.unfocus();
                  _text.text = often.label;
                  // The key finds every spelling of the label.
                  _search(often.key);
                },
              ),
        overlapping: answer == null || isEmptyAnswer
            ? null
            : _Found(answer.found, text: answer.text),
        slivers: [
          if (hasNothing)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 40),
                child: EmptyState(
                  icon: AppIcon.history,
                  title: texts.activityEmptyTitle,
                  body: texts.activityEmptyBody,
                ),
              ),
            )
          else if (isEmptyAnswer)
            SliverToBoxAdapter(
              child: Semantics(
                liveRegion: true,
                child: EmptyState(
                  icon: AppIcon.search,
                  title: texts.searchNothing(answer!.text),
                  body: texts.searchNothingHint,
                ),
              ),
            )
          else if (rows != null)
            _Log(
              rows: rows,
              calendar: calendar!,
              isFound: answer != null,
              onNearEnd: answer == null && rows.length == logLimit
                  ? () => _askForMore(rows.length)
                  : null,
            ),
        ],
      ),
    );
  }
}

/// The way back to the field, once it has scrolled away.
class _SearchAgain extends StatelessWidget {
  const _SearchAgain({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: HeroPage.foldOf(context),
    builder: (context, fold, icon) => fold < 0.9
        ? const SizedBox.shrink()
        : IconButton(
            onPressed: onPressed,
            icon: icon!,
            tooltip: Texts.of(context).search,
          ),
    child: const LineIcon(AppIcon.search),
  );
}

/// The field, and below it what is searched for often.
class _Search extends ConsumerWidget {
  const _Search({
    required this.field,
    required this.isSearching,
    required this.onOften,
  });

  final Widget field;
  final bool isSearching;
  final ValueChanged<OftenSearched> onOften;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final often = ref.watch(oftenSearchedProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(padding: const EdgeInsets.fromLTRB(20, 6, 20, 0), child: field),
        if (often.isNotEmpty && !isSearching)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: OftenChips(often: often, onChosen: onOften),
          ),
      ],
    );
  }
}

/// How many there are and when it was the last time, with a way to add that
/// once more.
class _Found extends ConsumerWidget {
  const _Found(this.found, {required this.text});

  final ActivityFound found;
  final String text;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final format = ref.watch(moneyFormatProvider);
    final last = found.lastTime;
    final words = Semantics(
      liveRegion: true,
      child: MoneyText(
        foundText(
          context,
          found,
          format,
          text: text,
          today: ref.watch(todayProvider),
        ),
        strong: [
          texts.searchFound(found.count),
          if (last != null) format(last.amount),
        ],
        style: TextStyles.of(context).body,
      ),
    );
    final again = last == null || last.kind != LogKind.expense
        ? null
        : PillButton(
            texts.addAgain,
            onPressed: () => context.push('/entry/new?like=${last.id}'),
          );
    return SurfaceCard(
      radius: 24,
      padding: const EdgeInsets.fromLTRB(16, 9, 12, 9),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: 40,
          minWidth: double.infinity,
        ),
        child: again == null
            ? Align(alignment: AlignmentDirectional.centerStart, child: words)
            : LayoutBuilder(
                builder: (context, size) {
                  final button = Lettering.of(
                    context,
                  ).widthOf(texts.addAgain, TextStyles.of(context).smallButton);
                  // Below the words where it would leave them too little room.
                  return size.maxWidth - button - 48 < 118
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 4,
                          children: [words, again],
                        )
                      : Row(
                          spacing: 12,
                          children: [
                            Expanded(child: words),
                            again,
                          ],
                        );
                },
              ),
      ),
    );
  }
}

/// The rows under the names of their months: as one card for each day or, for
/// what was found, with the day in every row. Found rows are mostly the only
/// ones of their day.
class _Log extends ConsumerWidget {
  const _Log({
    required this.rows,
    required this.calendar,
    required this.isFound,
    this.onNearEnd,
  });

  final List<ActivityRow> rows;
  final MonthCalendar calendar;
  final bool isFound;

  /// Null when there is nothing more to read, and for what was found.
  final VoidCallback? onNearEnd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final format = ref.watch(moneyFormatProvider);
    final categories = {
      for (final category
          in ref.watch(allCategoriesProvider).value ?? const <CategoryRow>[])
        category.id: category,
    };
    Widget tile(int index) => _tile(context, rows[index], format, categories);
    // Where each month or day begins, and ends with the next one.
    List<(int, int)> parts(bool Function(Day day, Day before) isNew) {
      final starts = [
        for (var i = 0; i < rows.length; i++)
          if (i == 0 || isNew(rows[i].day, rows[i - 1].day)) i,
      ];
      return [
        for (final (i, start) in starts.indexed)
          (start, i + 1 < starts.length ? starts[i + 1] : rows.length),
      ];
    }

    Widget monthTitle(int start) => Padding(
      padding: EdgeInsets.only(top: start == 0 ? 6 : 22),
      child: SectionHeader(
        title: monthName(context, calendar.containing(rows[start].day)),
      ),
    );
    bool isOtherMonth(Day day, Day before) =>
        calendar.containing(day).id != calendar.containing(before).id;

    if (isFound) {
      return SliverMainAxisGroup(
        slivers: [
          for (final (start, end) in parts(isOtherMonth)) ...[
            SliverToBoxAdapter(child: monthTitle(start)),
            SliverGroupedList(
              count: end - start,
              itemBuilder: (context, index) => tile(start + index),
            ),
          ],
        ],
      );
    }

    final days = parts((day, before) => day != before);
    return SliverList.builder(
      itemCount: days.length,
      itemBuilder: (context, index) {
        final (start, end) = days[index];
        if (end >= rows.length - 20) onNearEnd?.call();
        final day = rows[start].day;
        final isNewMonth = start == 0 || isOtherMonth(day, rows[start - 1].day);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isNewMonth) monthTitle(start),
            _DayName(dayName(context, day, today), isFirst: isNewMonth),
            GroupedList(children: [for (var i = start; i < end; i++) tile(i)]),
          ],
        );
      },
    );
  }

  Widget _tile(
    BuildContext context,
    ActivityRow row,
    MoneyFormat format,
    Map<String, CategoryRow> categories,
  ) {
    final month = calendar.containing(row.day);
    return LogRow(
      key: ValueKey(row.id),
      day: isFound ? shortDate(context, row.day) : null,
      kind: row.kind,
      text: row.text,
      amount: row.amount,
      format: format,
      category: categories[row.categoryId]?.look,
      fromGoal: row.fromGoal,
      cameBack: row.cameBack,
      note: row.note,
      isShare: row.isShare,
      isFromBefore: row.isFromBefore,
      billMonth: row.kind == LogKind.bill && month.id != row.monthId
          ? monthName(context, calendar.withId(row.monthId))
          : null,
      onTap: switch (row.kind) {
        LogKind.expense => () => context.push('/entry/${row.id}'),
        LogKind.moneyBack => () => context.push('/back/${row.id}'),
        LogKind.income => () => context.push('/income/${row.id}'),
        LogKind.bill => () => context.push('/bills/item/${row.id}'),
        LogKind.setAside || LogKind.takeOut =>
          row.goalId == null
              ? null
              : () => context.push('/goals/item/${row.goalId}'),
        LogKind.lent ||
        LogKind.gotBack ||
        LogKind.borrowed ||
        LogKind.paidBack => () => context.push(switch (row.expenseId) {
          // It is changed with its bill.
          final expense? => '/entry/$expense',
          null => '/people/move/${row.id}',
        }),
      },
    );
  }
}

class _DayName extends StatelessWidget {
  const _DayName(this.text, {required this.isFirst});

  final String text;

  /// Right below the name of its month.
  final bool isFirst;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(22, isFirst ? 0 : 14, 22, 6),
    child: Semantics(
      header: true,
      child: Text(text, style: TextStyles.of(context).sectionNote),
    ),
  );
}
