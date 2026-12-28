import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../data/files/pdf_writer.dart';
import '../../domain/calendar.dart';
import '../../domain/year_review.dart';
import '../../l10n/app_localizations.dart';
import '../../state/year.dart';
import '../../ui/charts/year_categories.dart';
import '../../ui/charts/year_months.dart';
import '../../ui/dates.dart';
import '../../ui/money_format.dart';
import '../../ui/money_text.dart';
import '../../ui/off_screen.dart';
import '../../ui/palette.dart';
import '../../ui/text_styles.dart';
import 'year_lines.dart';

/// A4 at 96 points to an inch, where the letters of the app have the size of
/// those in a book.
const _paper = Size(794, 1123);
const _margin = EdgeInsets.fromLTRB(60, 52, 60, 40);
const _footer = 34.0;

/// 200 to an inch: sharp when printed, and still a small file.
const _sharpness = 200 / 96;

/// The year as a PDF, or null when [isWanted] says no meanwhile. One page after
/// the other, because the picture of a page takes a lot of memory.
Future<Uint8List?> yearPaper(
  BuildContext context,
  ShownYear shown, {
  required MoneyFormat format,
  required Day today,
  required bool Function() isWanted,
}) async {
  assert(!format.isHidden);
  final texts = Texts.of(context);
  final offScreen = OffScreen(context);
  final year = yearName(context, shown.year);
  final writer = PdfWriter(
    title: '${texts.yearReview} $year',
    language: Localizations.localeOf(context).toLanguageTag(),
  );
  final madeOn = fullDate(context, today);
  final pages = _arrange(
    _blocks(context, shown, format, year),
    (block) => offScreen.heightOf(block, _paper.width - _margin.horizontal),
  );
  for (final (index, blocks) in pages.indexed) {
    final page = await offScreen.draw(
      _Page(
        blocks: blocks,
        start: '${texts.appName}, $madeOn',
        end: texts.yearPdfPage(index + 1, pages.length),
      ),
      size: _paper,
      sharpness: _sharpness,
    );
    if (!isWanted()) return null;
    final picture = await PdfPicture.of(
      page.rgba,
      width: page.width,
      height: page.height,
    );
    if (!isWanted()) return null;
    writer.addPage(picture, words: page.words);
  }
  return writer.finish();
}

/// Fills one page after the other. A block is never broken.
List<List<Widget>> _arrange(
  List<Widget> blocks,
  double Function(Widget block) heightOf,
) {
  final room = _paper.height - _margin.vertical - _footer;
  final pages = <List<Widget>>[[]];
  var used = 0.0;
  for (final block in blocks) {
    final height = heightOf(block);
    if (used + height > room && pages.last.isNotEmpty) {
      pages.add([]);
      used = 0;
    }
    pages.last.add(block);
    used += height;
  }
  return pages;
}

List<Widget> _blocks(
  BuildContext context,
  ShownYear shown,
  MoneyFormat format,
  String year,
) {
  final texts = Texts.of(context);
  final review = shown.review;
  final comparison = review.comparison;
  final before = yearName(context, shown.year - 1);
  List<Widget> list(String title, List<YearLine> lines, {String? text}) => [
    for (final (index, line) in lines.indexed)
      // The title is never left alone at the end of a page.
      if (index == 0)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Title(title, text: text),
            _Line(line),
          ],
        )
      else
        _Line(line),
  ];
  return [
    _Start(
      title: texts.yearReview,
      year: year,
      cost: review.isGoingOn ? texts.yearCostSoFar : texts.yearCost,
      amount: format(review.totals.billsAndSpending),
    ),
    YearSum(review: review, format: format),
    _Notes(sumNotes(context, review, format)),
    Padding(
      padding: const EdgeInsets.only(top: 22),
      // The table below says the same.
      child: ExcludeSemantics(
        child: YearMonths(
          months: review.months,
          firstLogged: shown.data.firstLogged,
          format: format,
          height: 170,
        ),
      ),
    ),
    if (mostExpensive(context, review, format) case final words?)
      _Notes([words]),
    _Months(shown: shown, format: format),
    Padding(
      padding: const EdgeInsets.only(top: 24),
      child: YearCategories(
        totals: review.totals,
        order: shown.order,
        lookOf: categoryLooks(texts, shown),
        format: format,
        most: 12,
      ),
    ),
    ...list(
      texts.yearExpenses,
      expenseLines(context, shown, format),
      text: texts.yearExpensesHint,
    ),
    if (comparison != null)
      ...list(
        texts.yearCompared(before),
        comparisonLines(context, shown, format),
        text: texts.yearComparedMonths(monthList(context, comparison.months)),
      ),
    ...list(
      texts.yearDearer,
      dearerLines(context, shown, format),
      text: texts.yearDearerHint,
    ),
    ...list(texts.yearGoals, goalLines(context, shown, format)),
  ];
}

class _Page extends StatelessWidget {
  const _Page({required this.blocks, required this.start, required this.end});

  final List<Widget> blocks;
  final String start;
  final String end;

  @override
  Widget build(BuildContext context) {
    final style = TextStyles.of(context).rowDetail;
    return Padding(
      padding: _margin,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...blocks,
          const Spacer(),
          SizedBox(
            height: _footer,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(start, style: style),
                Text(end, style: style),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Start extends StatelessWidget {
  const _Start({
    required this.title,
    required this.year,
    required this.cost,
    required this.amount,
  });

  final String title;
  final String year;
  final String cost;
  final String amount;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 24,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: styles.label),
                Text(year, style: styles.goalMoney),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(cost, style: styles.label),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(amount, style: styles.screenMoney),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.title, {this.text});

  final String title;
  final String? text;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 26, bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 2,
        children: [
          Text(title, style: styles.section),
          if (text case final text?) Text(text, style: styles.rowDetail),
        ],
      ),
    );
  }
}

class _Notes extends StatelessWidget {
  const _Notes(this.notes);

  final List<String> notes;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final note in notes)
        Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(note, style: TextStyles.of(context).rowDetail),
        ),
    ],
  );
}

class _Line extends StatelessWidget {
  const _Line(this.line);

  final YearLine line;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          spacing: 12,
          children: [
            line.picture,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    line.title,
                    style: styles.rowTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (line.details case final details?)
                    Text(details, style: styles.rowDetail),
                ],
              ),
            ),
            MoneyText(line.amount, style: styles.fieldMoney),
          ],
        ),
      ),
    );
  }
}

/// The months in rows, with a sum below them that is the one at the start.
class _Months extends StatelessWidget {
  const _Months({required this.shown, required this.format});

  final ShownYear shown;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final line = BorderSide(color: Palette.of(context).line);
    final review = shown.review;
    final totals = review.totals;
    final hasLent = review.months.any((month) => month.lent != 0);

    TableRow row(
      Widget name,
      List<String> amounts, {
      TextStyle? style,
      bool hasLine = true,
    }) => TableRow(
      decoration: BoxDecoration(border: hasLine ? Border(top: line) : null),
      children: [
        Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: name),
        for (final amount in amounts)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 8),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              // Long amounts shrink rather than break. The names above them may
              // take two lines.
              child: hasLine
                  ? FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(amount, style: style ?? styles.blockMoney),
                    )
                  : Text(amount, style: style, textAlign: TextAlign.end),
            ),
          ),
      ],
    );
    List<String> amounts(
      int moneyIn,
      int bills,
      int spending,
      int setAside,
      int lent,
      int left,
    ) => [
      for (final amount in [
        moneyIn,
        bills,
        spending,
        setAside,
        if (hasLent) lent,
        left,
      ])
        format(amount),
    ];

    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Table(
        columnWidths: const {0: FlexColumnWidth(1.45)},
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          row(
            Text(texts.tabMonth, style: styles.rowDetail),
            [
              texts.yearMoneyIn,
              texts.tabBills,
              texts.spending,
              texts.yearSetAside,
              if (hasLent) texts.lineLent,
              texts.yearLeft,
            ],
            style: styles.rowDetail,
            hasLine: false,
          ),
          for (final YearMonth month in review.months)
            row(
              Text(
                yearMonthName(context, month, shown.data.firstLogged),
                style: styles.bodySoft.copyWith(color: styles.ink),
              ),
              amounts(
                month.moneyIn,
                month.bills,
                month.spending,
                month.setAside,
                month.lent,
                month.left,
              ),
            ),
          row(
            Text(texts.yearTotal, style: styles.rowTitle),
            amounts(
              totals.moneyIn,
              totals.bills,
              totals.spending,
              totals.setAside,
              totals.lent,
              totals.left,
            ),
          ),
        ],
      ),
    );
  }
}
