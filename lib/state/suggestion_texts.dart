/// Puts suggestions into words, so that every page says the same.
library;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/db/app_database.dart';
import '../data/stores/activity_store.dart';
import '../domain/bill_habits.dart';
import '../domain/calendar.dart';
import '../domain/double_check.dart';
import '../domain/month_range.dart';
import '../domain/models.dart';
import '../domain/note_key.dart';
import '../domain/note_memory.dart';
import '../domain/suggestions.dart';
import '../domain/usual_expenses.dart';
import '../domain/what_it_leaves.dart';
import '../domain/yearly_costs.dart';
import '../l10n/app_localizations.dart';
import '../ui/category_look.dart';
import '../ui/dates.dart';
import '../ui/money_format.dart';
import 'entry_hints.dart';
import 'month_hints.dart';
import 'suggestions.dart';

String _nameOf(Texts texts, CategoryRow? category) =>
    categoryName(texts, name: category?.name, builtIn: category?.builtIn);

String _monthOf(BuildContext context, int month) =>
    DateFormat.MMMM(Localizations.localeOf(context).toString())
        .format(DateTime.utc(2000, month));

/// The switch for [kind].
String kindName(Texts texts, SuggestionKind kind) => switch (kind) {
  SuggestionKind.usual => texts.suggestUsual,
  SuggestionKind.notes => texts.suggestNotes,
  SuggestionKind.bills => texts.suggestBills,
  SuggestionKind.twice => texts.suggestTwice,
  SuggestionKind.leaves => texts.suggestLeaves,
  SuggestionKind.range => texts.suggestRange,
  SuggestionKind.monthly => texts.suggestMonthly,
  SuggestionKind.amounts => texts.suggestAmounts,
  SuggestionKind.yearly => texts.suggestYearly,
  SuggestionKind.festivals => texts.suggestFestivals,
};

// Adding an expense

/// What a screen reader says for the close button of the row.
String stopLabel(Texts texts, EntryHint hint) => switch (hint) {
  NotesHint() => texts.stopNotes,
  BillHint() => texts.stopBills,
  CategoryHint() => texts.stopCategories,
  UsualHint() => texts.stopUsual,
};

/// "Chai ₹20", or "Petrol" when no amount is filled in.
String usualLabel(Texts texts, UsualChip chip, MoneyFormat format) {
  final UsualExpense(:label, :amount) = chip.usual;
  final name = label.isEmpty ? _nameOf(texts, chip.category) : label;
  return amount == null || format.isHidden
      ? name
      : texts.usualWithAmount(name, format(amount));
}

String usualReason(Texts texts, UsualExpense usual) =>
    texts.usualReason(usual.days, UsualExpense.lookBack);

/// Stands beside "Tick Internet".
String billHintText(BuildContext context, FixedItemRow bill) {
  final texts = Texts.of(context);
  return switch (bill.dueDate) {
    final due? => texts.billTickHint(shortDate(context, due)),
    null => texts.billTickHintNoDate,
  };
}

/// Why a category is suggested.
String rememberedText(Texts texts, CategoryHint hint) {
  final RememberedCategory(:reason, :about, :times) = hint.remembered;
  final category = _nameOf(texts, hint.category);
  return switch (reason) {
    MemoryReason.always => texts.noteWasAlways(about, category, times),
    MemoryReason.mostly => texts.noteWasMostly(about, category),
    MemoryReason.word => texts.noteWord(about),
  };
}

/// What an expense leaves, and below it what that is for each day. The amounts
/// stand out in their line. [goal] is the name of the goal that pays.
({String text, String? amount, String? perDayText, String? perDay}) leavesText(
  Texts texts,
  WhatItLeaves leaves,
  MoneyFormat format, {
  String? goal,
}) {
  final WhatItLeaves(:kind, :left, :over) = leaves;
  if (kind == Leaves.goalPays && goal != null) {
    return (
      text: texts.leavesGoalPays(goal),
      amount: null,
      perDayText: null,
      perDay: null,
    );
  }
  final amount = format(kind == Leaves.tooMuch ? over : left);
  final perDay = switch (leaves.perDay) {
    final perDay? => format.roughly(perDay),
    null => null,
  };
  return (
    text: kind == Leaves.tooMuch
        ? texts.leavesTooMuch(amount)
        : texts.leaves(amount),
    amount: amount,
    perDayText: perDay == null ? null : texts.leavesPerDay(perDay),
    perDay: perDay,
  );
}

/// Goes on from [saved], such as "₹450 for Groceries saved".
String repeatedText(
  BuildContext context,
  AlreadyThere there,
  MoneyFormat format, {
  required String saved,
}) {
  final texts = Texts.of(context);
  switch (there) {
    case AlreadyAdded(:final expense):
      final minute = expense.minuteOfDay;
      if (minute == null) return texts.savedAlreadyThere(saved);
      return texts.savedAlsoAt(
        saved,
        timeName(context, hour: minute ~/ 60, minute: minute % 60),
      );
    case AlreadyPaid(:final bill):
      return texts.savedBillPaid(saved, bill.name, format(bill.cost));
  }
}

/// After an expense got another category.
String moreToMoveText(
  BuildContext context,
  MoreToMove more,
  Map<String, CategoryRow> categories, {
  required Day today,
}) {
  final texts = Texts.of(context);
  final MoreToMove(:ids, :note, :month) = more;
  final to = _nameOf(texts, categories[more.to]);
  final from = _nameOf(texts, categories[more.from]);
  return month.contains(today)
      ? texts.movedMore(to, ids.length, note, from)
      : texts.movedMoreIn(
          to,
          ids.length,
          note,
          monthName(context, month),
          from,
        );
}

// Month

/// The words of a card. [done] is what the message says after [yes], and null
/// when [yes] only opens the Add goal sheet.
typedef CardWords = ({String title, String reason, String yes, String? done});

CardWords cardWords(BuildContext context, MonthCard card, MoneyFormat format) {
  final texts = Texts.of(context);
  switch (card) {
    case CountedTwiceCard(
      pair: CountedTwice(:final bill, :final expense),
      :final category,
    ):
      // "The Internet bill bill" would be one too many.
      final saysBill = noteKey(bill.name)
          .split(' ')
          .any(const {'bill', 'bills', 'बिल'}.contains);
      final say = saysBill ? texts.countedTwiceBill : texts.countedTwice;
      return (
        title: say(
          format(expense.amount),
          _nameOf(texts, category),
          shortDate(context, expense.day),
          bill.name,
        ),
        reason: bill.status == FixedStatus.paid
            ? texts.countedTwicePaid(format(bill.cost))
            : texts.countedTwiceReason(format(bill.planned)),
        yes: texts.countedTwiceYes,
        done: texts.countedTwiceDone(bill.name),
      );
    case MonthlyCard(:final expense) when expense.every > 1:
      return (
        title: texts.seldom(
          expense.label,
          format(expense.amount),
          expense.every,
        ),
        reason: texts.seldomReason(expense.every),
        yes: texts.monthlyYes,
        done: texts.monthlyDone(expense.label),
      );
    case MonthlyCard(:final expense):
      return (
        title: texts.monthly(
          expense.label,
          format(expense.amount),
          '${expense.dueDay}',
        ),
        reason: texts.monthlyReason,
        yes: texts.monthlyYes,
        done: texts.monthlyDone(expense.label),
      );
    case YearlyCard(:final cost):
      return (
        title: texts.yearlyPaid(cost.name, format(cost.amount)),
        reason: texts.yearlyPaidReason,
        yes: texts.yearlySave,
        done: null,
      );
  }
}

/// The two lines at the foot of the ledger. `amounts` is the part of `text` from
/// the first amount to the second.
({String lead, String text, String amounts}) rangeText(
  Texts texts,
  MonthRange range,
  MoneyFormat format,
) {
  final MonthRange(:low, :high, :months) = range;
  final isOver = high < 0;
  final first = format(isOver ? -high : low.abs());
  final second = format(isOver ? -low : high);
  final text = isOver
      ? texts.rangeOver(first, second)
      : low < 0
      ? texts.rangeOverToLeft(first, second)
      : texts.rangeLeft(first, second);
  return (
    lead: range.areLatest
        ? texts.rangeLatest(months)
        : texts.rangeEarlier(months),
    text: text,
    amounts: text.substring(
      text.indexOf(first),
      text.lastIndexOf(second) + second.length,
    ),
  );
}

/// Where the range comes from, for the sheet behind the line.
List<String> rangeDetails(Texts texts, MonthRange range, MoneyFormat format) =>
    [
      texts.rangeSpent(
        range.days,
        format(range.leastSpent),
        format(range.mostSpent),
      ),
      if (range.goalsToCome > 0) texts.rangeGoals(format(range.goalsToCome)),
    ];

// Setting up a month

/// The chip under a bill, and the reason below it. The amount that was paid in
/// the month being copied says why in the chip itself.
({String chip, String? reason}) betterAmountText(
  BuildContext context,
  BetterAmount better,
  MoneyFormat format, {
  required Period to,
}) {
  final texts = Texts.of(context);
  final amount = format(better.amount);
  return switch (better.reason) {
    AmountReason.lastPaid => (chip: texts.useActual(amount), reason: null),
    AmountReason.sameTwice => (
      chip: texts.useAmount(amount),
      reason: texts.amountSameTwice,
    ),
    AmountReason.season => (
      chip: texts.useAmount(amount),
      reason: texts.amountSeason(shortMonthName(context, to)),
    ),
    AmountReason.middle => (
      chip: texts.useAmount(amount),
      reason: texts.amountMiddle(
        format(better.outOf[0]),
        format(better.outOf[1]),
        format(better.outOf[2]),
      ),
    ),
  };
}

// Plan

/// A row of "Coming up".
({String title, String reason}) comingUpText(
  BuildContext context,
  YearlyCost cost,
  MoneyFormat format, {
  required Day today,
}) {
  final texts = Texts.of(context);
  final month = _monthOf(context, cost.paidOn.month);
  final date = shortDate(context, cost.next(today));
  final amount = format(cost.amount);
  // Seen from November, last January was not last year.
  final isThisYear = cost.paidOn.year == today.year;
  return (
    title: isThisYear
        ? texts.comingThisYear(cost.name, date, amount)
        : texts.coming(cost.name, date, amount),
    reason: cost.years > 1
        ? texts.comingReasonTwice(month)
        : isThisYear
        ? texts.comingReasonThisYear(month)
        : texts.comingReason(month),
  );
}

// Activity

/// Above the results of a search for [text].
String foundText(
  BuildContext context,
  ActivityFound found,
  MoneyFormat format, {
  required String text,
  required Day today,
}) {
  final texts = Texts.of(context);
  if (found.count == 0) return texts.searchNothing(text.trim());
  final count = texts.searchFound(found.count);
  final last = found.lastTime;
  if (last == null) return count;
  // Without a line break within the date.
  final date =
      (last.day.year == today.year
              ? shortDate(context, last.day)
              : fullDate(context, last.day))
          .replaceAll(' ', '\u00A0');
  return format.isHidden
      ? texts.searchLastNoAmount(count, date)
      : texts.searchLast(count, date, format(last.amount));
}
