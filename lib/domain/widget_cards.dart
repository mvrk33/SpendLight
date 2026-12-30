/// What each of the small widgets on the home screen may say on each of the
/// coming days.
///
/// The database is closed while the app is locked, so the open app works out
/// every day ahead, as if nothing new was entered. Nothing here puts anything
/// into words, and a day for which nothing true can be said has no answer.
library;

import 'dart:math';

import 'calendar.dart';
import 'models.dart';
import 'month_rules.dart';
import 'occasions.dart';
import 'quick_entry.dart';

/// The widgets beside the one for what is left. Android's side knows them by
/// these names, so they stay the same for good.
enum WidgetKind {
  today,
  bill,
  quickAdd,
  goals,
  occasion,
  week,
  festivals,
  whereItWent,
  split,
  loan,
  slim;

  /// Whether something can be added or ticked off on it.
  bool get adds =>
      this == bill || this == quickAdd || this == split || this == slim;
}

/// What bars count in.
const wholeBar = 1000;

int _barOf(int part, int whole) =>
    part <= 0 || whole <= 0 ? 0 : (part * wholeBar ~/ whole).clamp(1, wholeBar);

/// The days from [from] to [until], both included, up to the first one about
/// which [answer] has nothing to say.
List<({Day day, T answer})> eachDay<T extends Object>({
  required Day from,
  required Day until,
  required T? Function(Day day) answer,
}) {
  final days = <({Day day, T answer})>[];
  for (var day = from; day <= until; day = day.addDays(1)) {
    final what = answer(day);
    if (what == null) break;
    days.add((day: day, answer: what));
  }
  return days;
}

/// How far ahead anything is worked out that does not end with a month.
const farthestAhead = 45;

// 1. Today

/// [left] is below zero when more was spent than the day had.
typedef TodayLeft = ({int left, int perDay, int spent, int lit});

/// Null outside the month.
TodayLeft? todayLeft(MonthInput month, Day day) {
  final summary = MonthSummary.of(month, today: day);
  final perDay = summary.perDay;
  if (perDay == null) return null;
  final left = perDay - summary.spentToday;
  return (
    left: left,
    perDay: perDay,
    spent: summary.spentToday,
    lit: _barOf(left, perDay),
  );
}

// 2. Next bill

/// A bill that nobody has paid yet. Without an [itemId] it is only expected, in
/// a month that is not set up.
typedef OpenBill = ({
  String seriesId,
  String? itemId,
  String name,

  /// Zero as long as nobody knows how much it will be.
  int amount,
  Day? due,
});

/// The bill to pay first: the one that is due longest, or next. Those without a
/// day come after all others. It stays the same on later days, because only the
/// user knows that it was paid.
OpenBill? nextBill(Iterable<OpenBill> bills) {
  OpenBill? first;
  for (final bill in bills) {
    if (first == null || _isSooner(bill.due, first.due)) first = bill;
  }
  return first;
}

bool _isSooner(Day? a, Day? b) => a != null && (b == null || a < b);

/// Bills that are saved, and after them those that are only [expected]. One that
/// is saved for the same day is not there twice, whether it is open or [settled].
List<OpenBill> openBills({
  required Iterable<OpenBill> saved,
  required Iterable<OpenBill> expected,
  Set<(String seriesId, Day due)> settled = const {},
}) {
  final known = {
    ...settled,
    for (final bill in saved)
      if (bill.due case final due?) (bill.seriesId, due),
  };
  return [
    ...saved,
    for (final bill in expected)
      if (!known.contains((bill.seriesId, bill.due))) bill,
  ];
}

/// The last day on which a widget may name [bill]. One that is saved stays the
/// one to pay first until the user says that it was paid. One without a day or
/// that is only expected stays until the month ends or it is due, because the
/// next month can have another one.
Day billShownUntil(OpenBill? bill, {required Day today, required Day lastDay}) {
  final due = bill?.due;
  final farthest = today.addDays(farthestAhead);
  if (due != null && bill?.itemId != null) return farthest;
  final until = due != null && due > lastDay ? due : lastDay;
  return until < farthest ? until : farthest;
}

// 4. Goals

/// How much of a goal is there, for its bar.
int goalPart(int saved, int target) =>
    saved >= target ? wholeBar : _barOf(saved, target);

// 5. A festival or a trip, and 7. those of the month

typedef PlannedOccasion = ({
  String id,
  String name,
  OccasionKind kind,
  Day start,
  Day? end,
  int? budget,
  int spent,
});

/// The one that is going on or comes next. The [chosen] one stays until it is
/// over or gone, and then the next one takes its place.
({PlannedOccasion occasion, OccasionTime time})? occasionOn(
  Iterable<PlannedOccasion> occasions,
  Day day, {
  String? chosen,
}) {
  ({PlannedOccasion occasion, OccasionTime time})? next;
  for (final occasion in occasions) {
    final time = occasionTime(
      start: occasion.start,
      end: occasion.end,
      today: day,
    );
    if (time.phase == OccasionPhase.past) continue;
    final found = (occasion: occasion, time: time);
    if (occasion.id == chosen) return found;
    if (next == null || occasion.start < next.occasion.start) next = found;
  }
  return next;
}

/// Those of [month] that are not over on [day], the first one first.
List<PlannedOccasion> occasionsLeftIn(
  Period month,
  Iterable<PlannedOccasion> occasions,
  Day day,
) => [
  for (final occasion in occasions)
    if (occasion.start < month.end)
      if ((occasion.end ?? occasion.start) >= day &&
          (occasion.end ?? occasion.start) >= month.start)
        occasion,
]..sort((a, b) => a.start.compareTo(b.start));

// 6. This week

typedef WeekBar = ({Day day, int spent, int height});
typedef WeekSpent = ({int total, List<WeekBar> bars});

Day mondayOf(Day day) => day.addDays(DateTime.monday - day.weekday);

/// Two weeks more. After that an empty one would say little.
Day weekShownUntil(Day today) => mondayOf(today).addDays(3 * 7 - 1);

/// Everyday spending from Monday to [day]. Bills are not in it. What is entered
/// for days after [day] counts when they come.
WeekSpent weekSpent(Map<Day, int> everydayByDay, Day day) {
  final monday = mondayOf(day);
  final spent = [
    for (var i = 0; i < 7; i++)
      if (monday.addDays(i) case final one)
        one > day ? 0 : everydayByDay[one] ?? 0,
  ];
  final most = spent.reduce(max);
  return (
    total: spent.fold(0, (sum, amount) => sum + amount),
    bars: [
      for (final (i, amount) in spent.indexed)
        (
          day: monday.addDays(i),
          spent: amount,
          // More can come back on a day than was spent.
          height: _barOf(amount, most),
        ),
    ],
  );
}

// 8. Where it went

typedef CategorySpent = ({String? categoryId, int spent, int width});

/// The categories that took the most. Bills that nobody has paid yet are still
/// in hand, so they are not in it.
List<CategorySpent> whereItWent(MonthSummary summary, {int most = 4}) {
  final spent = [
    for (final MapEntry(key: id, value: amount) in summary.byCategory.entries)
      if (amount - (summary.openByCategory[id] ?? 0) case final gone
          when gone > 0)
        (id: id, amount: gone),
  ]..sort((a, b) => b.amount.compareTo(a.amount));
  return [
    for (final one in spent.take(most))
      (
        categoryId: one.id,
        spent: one.amount,
        width: _barOf(one.amount, spent.first.amount),
      ),
  ];
}

// 9. Split

/// Whom to show of all with whom something is open, the latest first: somebody
/// who owes the user, because that is what can be ticked off, or else somebody
/// the user owes. Null when all is settled.
int? personToShow(List<int> balances) {
  final owes = balances.indexWhere((balance) => balance > 0);
  if (owes >= 0) return owes;
  final owed = balances.indexWhere((balance) => balance < 0);
  return owed < 0 ? null : owed;
}

// 10. Loan

/// The part of a loan that is paid off. Null without the sum first borrowed.
int? loanPart({required int balance, required int? original}) =>
    original == null ? null : _barOf(original - balance, original);

// Words

/// One thing that a widget says, in words that are ready to be shown while the
/// app is locked. Android's side only puts it in its place.
final class WidgetCard {
  const WidgetCard({
    required this.title,
    this.big = '',
    this.line = '',
    this.foot = '',
    this.bar,
    this.icon,
    this.isOver = false,
    this.hasUnit = false,
    this.counts = false,
    this.waitsFor,
    this.rows = const [],
    this.week = const [],
    this.said,
    this.tap,
    this.about,
  });

  final String title;

  /// The amount, or what else matters most.
  final String big;
  final String line;
  final String foot;

  /// Out of [wholeBar]. No bar when it is null.
  final int? bar;

  /// The name of its picture in `assets/icons3d`.
  final String? icon;

  /// More than there was, by [big].
  final bool isOver;

  /// [big] is a number with a word such as "days", which is written smaller.
  final bool hasUnit;

  /// Whether what waits in the inbox of the home screen will change it.
  final bool counts;

  /// The ID of a [WidgetTick] on another widget that will change this one.
  final String? waitsFor;
  final List<WidgetRow> rows;
  final List<({String name, int height, bool isToday})> week;

  /// For a screen reader, where the words on it are not enough.
  final String? said;

  /// What can be ticked off right there.
  final WidgetTick? tap;

  /// The ID of what it is about, for the page that a tap opens.
  final String? about;

  Map<String, Object?> toJson() => {
    'title': title,
    if (big.isNotEmpty) 'big': big,
    if (line.isNotEmpty) 'line': line,
    if (foot.isNotEmpty) 'foot': foot,
    'bar': ?bar,
    'icon': ?icon,
    if (isOver) 'over': true,
    if (hasUnit) 'unit': true,
    if (counts) 'counts': true,
    'waitsFor': ?waitsFor,
    if (rows.isNotEmpty) 'rows': [for (final row in rows) row.toJson()],
    if (week.isNotEmpty)
      'week': [
        for (final (:name, :height, :isToday) in week)
          {'name': name, 'height': height, if (isToday) 'today': true},
      ],
    'said': ?said,
    'tap': ?tap?.toJson(),
    'about': ?about,
  };
}

/// One line of a list on a widget.
final class WidgetRow {
  const WidgetRow({
    required this.name,
    this.icon,
    this.detail = '',
    this.end = '',
    this.bar,
    this.isWish = false,
    this.about,
  });

  final String name;
  final String? icon;
  final String detail;

  /// At the end of the line, mostly an amount.
  final String end;
  final int? bar;

  /// [end] is something to do and no amount.
  final bool isWish;

  /// The ID of what it is about, when a tap on it opens a page of its own.
  final String? about;

  Map<String, Object?> toJson() => {
    'name': name,
    'icon': ?icon,
    if (detail.isNotEmpty) 'detail': detail,
    if (end.isNotEmpty) 'end': end,
    'bar': ?bar,
    if (isWish) 'wish': true,
    'about': ?about,
  };
}

/// "Paid" or "Got it" on a widget. [id] is the same as long as nothing has
/// changed, so that however often it is tapped, it is one and the same thing.
final class WidgetTick {
  const WidgetTick({
    required this.id,
    required this.kind,
    required this.about,
    required this.amount,
    required this.label,
    required this.asks,
    this.isInApp = false,
  });

  final String id;

  final TickKind kind;

  /// The ID of the bill or the person.
  final String about;
  final int amount;
  final String label;

  /// The question that has to be answered before anything is noted.
  final String asks;

  /// Whether its page has to ask first on which side of a balance check it was.
  /// Without that it could count twice. A tap then only opens the app.
  final bool isInApp;

  Map<String, Object?> toJson() => {
    'id': id,
    'kind': kind.name,
    'about': about,
    'amount': amount,
    'label': label,
    'asks': asks,
    if (isInApp) 'inApp': true,
  };
}

/// The key of a card in what is kept: its kind, and for an occasion which one.
String cardKey(WidgetKind kind, {String? occasion}) =>
    occasion == null ? kind.name : '${kind.name}:$occasion';

/// Days that say the same are kept as one, from the first to the last.
List<Map<String, Object?>> cardSpans(
  List<({Day day, WidgetCard answer})> days,
  String Function(Map<String, Object?> json) encode,
) {
  final spans = <Map<String, Object?>>[];
  String? last;
  for (final (:day, answer: card) in days) {
    final json = card.toJson();
    final text = encode(json);
    if (text == last) {
      spans.last['until'] = '$day';
    } else {
      spans.add({'from': '$day', 'until': '$day', 'card': json});
      last = text;
    }
  }
  return spans;
}
