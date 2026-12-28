import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../state/files.dart';
import '../../state/insights.dart';
import '../../state/lock.dart';
import '../../state/providers.dart';
import '../../state/year.dart';
import '../../ui/balanced_text.dart';
import '../../ui/big_amount.dart';
import '../../ui/cards.dart';
import '../../ui/charts/year_categories.dart';
import '../../ui/charts/year_months.dart';
import '../../ui/confirm.dart';
import '../../ui/dates.dart';
import '../../ui/empty_state.dart';
import '../../ui/hero_page.dart';
import '../../ui/hidden_card.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/list_row.dart';
import '../../ui/money_format.dart';
import '../../ui/money_text.dart';
import '../../ui/page_start.dart';
import '../../ui/text_styles.dart';
import 'year_lines.dart';
import 'year_paper.dart';

/// A whole year on one page: what came in, where it went, and what was
/// different. Amounts only, without praise or advice.
class YearScreen extends ConsumerStatefulWidget {
  const YearScreen({super.key});

  @override
  ConsumerState<YearScreen> createState() => _YearScreenState();
}

class _YearScreenState extends ConsumerState<YearScreen> {
  /// Null for the one to begin with.
  int? _chosen;

  /// Stays on the page while another year is read.
  ShownYear? _last;
  var _isBusy = false;

  void _show(int year) => setState(() => _chosen = year);

  Future<void> _save(ShownYear shown, MoneyFormat format) async {
    if (_isBusy) return;
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (!await confirm(context, texts.yearPdf, texts.csvWarning) || !mounted) {
      return;
    }
    setState(() => _isBusy = true);
    String? message;
    try {
      final file = await yearPaper(
        context,
        shown,
        format: format,
        today: ref.read(todayProvider),
        // A lock closes this page, and then nothing more may be drawn.
        isWanted: () => mounted,
      );
      if (file == null || !mounted) return;
      final isSaved = await ref
          .read(lockProvider.notifier)
          .duringSystemScreen(
            () => ref
                .read(fileExchangeProvider)
                .save('spendlight-${shown.year}.pdf', file, 'application/pdf'),
          );
      message = isSaved ? texts.fileSaved : null;
    } on Object {
      message = texts.fileFailed;
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
    if (message != null && mounted) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final format = ref.watch(moneyFormatProvider);
    final read = ref.watch(yearProvider(_chosen));
    if (read.value case final value?) _last = value;
    final hasFailed = read.hasError && !read.hasValue;
    final shown = hasFailed ? null : _last;
    final asTables = ref.watch(insightTablesProvider).value ?? false;
    final year = _chosen ?? _last?.year;
    // What is still there from another year must not be pressed.
    final isOld = shown != null && shown.year != year;
    final data = _last?.data;
    final canGoBack = year != null && year > (data?.firstYear ?? year);
    final canGoOn = year != null && year < (data?.lastYear ?? year);
    final hasTables =
        shown != null &&
        !shown.review.isEmpty &&
        !format.isHidden &&
        !hasLargeText(context);

    return HeroPage(
      title: year == null ? texts.yearReview : yearName(context, year),
      note: year == null ? null : texts.yearReview,
      isTitleLive: true,
      actions: [
        if (_isBusy) const WorkingSign(),
        // Both always stay, so that a quick second tap never hits the other.
        IconButton(
          onPressed: canGoBack ? () => _show(year - 1) : null,
          icon: const LineIcon(AppIcon.previous),
          tooltip: texts.yearPrevious,
        ),
        IconButton(
          onPressed: canGoOn ? () => _show(year + 1) : null,
          icon: const LineIcon(AppIcon.next),
          tooltip: texts.yearNext,
        ),
        if (hasTables)
          IconButton(
            onPressed: () =>
                ref.read(settingsStoreProvider).setInsightTables(!asTables),
            icon: LineIcon(asTables ? AppIcon.bars : AppIcon.table),
            tooltip: asTables ? texts.insightsAsCharts : texts.insightsAsTables,
          ),
      ],
      space: 24,
      hero: shown == null || shown.review.isEmpty
          ? null
          : _Cost(shown: shown, format: format),
      overlap: 66,
      cardGap: 6,
      overlapping: shown == null || shown.review.isEmpty
          ? null
          : format.isHidden
          ? HiddenCard(
              onShow: () =>
                  ref.read(settingsStoreProvider).setHideAmounts(false),
            )
          : _Sum(shown: shown, format: format),
      slivers: [
        if (hasFailed)
          SliverToBoxAdapter(
            child: ReadFailed(
              onRetry: () => ref.invalidate(yearProvider(_chosen)),
            ),
          )
        else if (shown != null && shown.review.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 40),
              child: EmptyState(
                icon: AppIcon.calendar,
                title: texts.yearEmptyTitle(yearName(context, shown.year)),
                body: texts.yearEmptyBody,
              ),
            ),
          )
        else if (shown != null && !format.isHidden)
          SliverIgnorePointer(
            ignoring: isOld,
            sliver: SliverList.list(children: _parts(shown, format, asTables)),
          ),
      ],
    );
  }

  List<Widget> _parts(ShownYear shown, MoneyFormat format, bool asTables) {
    final texts = Texts.of(context);
    final review = shown.review;
    final comparison = review.comparison;
    final dearest = mostExpensive(context, review, format);
    final expenses = expenseLines(context, shown, format);
    final changes = comparisonLines(context, shown, format);
    final dearer = dearerLines(context, shown, format);
    final goals = goalLines(context, shown, format);
    final before = yearName(context, shown.year - 1);

    Widget list(String title, List<YearLine> lines, {String? text}) =>
        ExplainedSection(
          title: title,
          text: text,
          child: GroupedList(
            children: [
              for (final line in lines)
                ListRow(
                  leading: line.picture,
                  title: line.title,
                  details: line.details,
                  amount: line.amount,
                  onTap: switch (line.path) {
                    final path? => () => context.push(path),
                    null => null,
                  },
                ),
            ],
          ),
        );

    return [
      _ChartCard(
        children: [
          YearMonths(
            months: review.months,
            firstLogged: shown.data.firstLogged,
            format: format,
            asTable: asTables,
          ),
          if (dearest != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Balanced(
                child: MoneyText(
                  dearest,
                  strong: [
                    format(review.mostExpensive!.summary.billsAndSpending),
                  ],
                  style: TextStyles.of(context).bodySoft,
                ),
              ),
            ),
        ],
      ),
      _ChartCard(
        children: [
          YearCategories(
            // Starts folded again in another year.
            key: ValueKey(shown.year),
            totals: review.totals,
            order: shown.order,
            lookOf: categoryLooks(texts, shown),
            format: format,
            asTable: asTables,
          ),
        ],
      ),
      if (expenses.isNotEmpty)
        list(texts.yearExpenses, expenses, text: texts.yearExpensesHint),
      if (comparison != null)
        list(
          texts.yearCompared(before),
          changes,
          text: texts.yearComparedMonths(monthList(context, comparison.months)),
        )
      else if (review.hasYearBefore)
        ExplainedSection(
          title: texts.yearCompared(before),
          text: texts.yearNotCompared,
          child: const SizedBox.shrink(),
        ),
      if (dearer.isNotEmpty)
        list(texts.yearDearer, dearer, text: texts.yearDearerHint),
      if (goals.isNotEmpty) list(texts.yearGoals, goals),
      Padding(
        padding: const EdgeInsets.only(top: 20),
        child: GroupedList(
          lineStart: GroupedList.settingLine,
          children: [
            SettingRow(
              icon: AppIcon.download,
              title: texts.yearPdf,
              details: texts.yearPdfHint,
              onTap: _isBusy ? null : () => _save(shown, format),
            ),
          ],
        ),
      ),
    ];
  }
}

/// What the year cost, as the one large number.
class _Cost extends StatelessWidget {
  const _Cost({required this.shown, required this.format});

  final ShownYear shown;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final review = shown.review;
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 2, 22, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            review.isGoingOn ? texts.yearCostSoFar : texts.yearCost,
            style: TextStyles.of(context).label,
          ),
          BigAmount(review.totals.billsAndSpending, format: format),
        ],
      ),
    );
  }
}

class _Sum extends StatelessWidget {
  const _Sum({required this.shown, required this.format});

  final ShownYear shown;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: const EdgeInsets.fromLTRB(16, 9, 16, 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        YearSum(review: shown.review, format: format),
        for (final note in sumNotes(context, shown.review, format))
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Balanced(
              child: MoneyText(note, style: TextStyles.of(context).rowDetail),
            ),
          ),
      ],
    ),
  );
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: SurfaceCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );
}
