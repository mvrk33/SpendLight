/// Decides on which mornings to remind of which bills. Plain dates in, plain
/// dates out: the phone and the wording come later.
library;

import 'calendar.dart';
import 'copy_plan.dart';
import 'models.dart';

/// How much a reminder shows while the app is locked. Anything but [count] has
/// to be kept outside the encrypted data.
enum ReminderDetail { count, names, amounts }

final class ReminderSettings {
  const ReminderSettings({
    this.isOn = false,
    this.daysBefore = const {1},
    this.minuteOfDay = 9 * 60,
    this.newMonth = true,
    this.detail = ReminderDetail.count,
  });

  /// Reads what [toStored] wrote. Anything unclear becomes the default, because
  /// a damaged backup must not stop the app from starting.
  factory ReminderSettings.fromStored(Object? stored) {
    if (stored is! Map) return const ReminderSettings();
    const usual = ReminderSettings();
    final days = switch (stored['before']) {
      final List<Object?> list => {
        for (final day in list)
          if (day is int && choices.contains(day)) day,
      },
      _ => const <int>{},
    };
    return ReminderSettings(
      isOn: stored['on'] == true,
      daysBefore: days.isEmpty ? usual.daysBefore : days,
      minuteOfDay: switch (stored['at']) {
        final int at when at >= 0 && at < 24 * 60 => at,
        _ => usual.minuteOfDay,
      },
      newMonth: stored['newMonth'] != false,
      detail: ReminderDetail.values.asNameMap()[stored['show']] ?? usual.detail,
    );
  }

  /// Days before a bill is due that can be chosen.
  static const choices = [0, 1, 2, 3, 7];

  final bool isOn;
  final Set<int> daysBefore;
  final int minuteOfDay;

  /// Also remind to set up a new month.
  final bool newMonth;
  final ReminderDetail detail;

  Map<String, Object?> toStored() => {
    'on': isOn,
    'before': daysBefore.toList()..sort(),
    'at': minuteOfDay,
    'newMonth': newMonth,
    'show': detail.name,
  };

  ReminderSettings change({
    bool? isOn,
    Set<int>? daysBefore,
    int? minuteOfDay,
    bool? newMonth,
    ReminderDetail? detail,
  }) => ReminderSettings(
    isOn: isOn ?? this.isOn,
    daysBefore: daysBefore ?? this.daysBefore,
    minuteOfDay: minuteOfDay ?? this.minuteOfDay,
    newMonth: newMonth ?? this.newMonth,
    detail: detail ?? this.detail,
  );
}

final class ReminderBill {
  const ReminderBill({
    required this.seriesId,
    required this.name,
    required this.planned,
    required this.dueDate,
    this.reminder = BillReminder.toPay,
    this.isOpen = true,
  });

  final String seriesId;
  final String name;
  final int planned;
  final Day? dueDate;
  final BillReminder reminder;

  /// Neither paid nor skipped.
  final bool isOpen;

  bool get isAutomatic => reminder == BillReminder.automatic;
}

/// A month with the bills saved in it.
final class ReminderMonth {
  const ReminderMonth({
    required this.period,
    required this.isSetUp,
    required this.bills,
    required this.sources,
  });

  final Period period;
  final bool isSetUp;
  final List<ReminderBill> bills;

  /// The same bills, as they would be copied into another month, with all that
  /// do not come every month.
  final List<CopySource> sources;
}

/// Bills that will most likely come, in months that nobody has set up yet.
///
/// The locked app cannot look at its data, so the rent of the 3rd has to be
/// planned while the month before is still open. The rules are those of the New
/// month screen, so the two can never disagree. Nothing is saved.
///
/// [before] is the latest earlier month with bills. [months] follow each other.
/// `sources` says how every bill goes on after the last of them.
({List<ReminderBill> bills, List<Period> toSetUp, List<CopySource> sources})
expectedBills({
  required ReminderMonth? before,
  required List<ReminderMonth> months,
  required MonthCalendar calendar,
}) {
  final bills = <ReminderBill>[];
  final toSetUp = <Period>[];
  var from = before?.sources ?? const <CopySource>[];
  for (final month in months) {
    // Not every bill is in every month, so those are looked for further back.
    final seldom = from.where((source) => !source.rhythm.isOrdinary);
    if (month.isSetUp) {
      from = [...month.sources, ...seldom];
      continue;
    }
    final ready = CopyPlan.of(
      from: from,
      to: month.period,
      calendar: calendar,
      existing: {for (final bill in month.bills) bill.seriesId},
    ).ready;
    // Some people type the same bill again instead of copying it.
    final typed = [...month.bills];
    final expected = <CopySource>[];
    for (final row in ready) {
      final name = row.source.name.trim().toLowerCase();
      for (final date in row.dueDates) {
        final same = typed.indexWhere(
          (b) => b.name.trim().toLowerCase() == name && b.dueDate == date,
        );
        if (same >= 0) {
          typed.removeAt(same);
          continue;
        }
        if (!expected.contains(row.source)) expected.add(row.source);
        bills.add(
          ReminderBill(
            seriesId: row.source.seriesId,
            name: row.source.name,
            planned: row.source.planned,
            dueDate: date,
            reminder: row.source.reminder,
          ),
        );
      }
    }
    if (month.bills.isEmpty && expected.isNotEmpty) toSetUp.add(month.period);
    from = [...month.sources, ...expected, ...seldom];
  }
  return (bills: bills, toSetUp: toSetUp, sources: from);
}

/// One morning on which the phone says something.
final class PlannedReminder {
  const PlannedReminder({
    required this.day,
    required this.until,
    required this.bills,
    this.toSetUp,
    this.isLast = false,
  });

  final Day day;

  /// The last day on which it is still worth showing.
  final Day until;

  /// By due date, then by name.
  final List<ReminderBill> bills;
  final Period? toSetUp;

  /// From here on, months are not planned until the app is opened again.
  final bool isLast;

  /// The same for a day however often it is planned.
  int get id => day.year * 10000 + day.month * 100 + day.day;
}

/// iOS keeps 64 at most.
const _mostReminders = 60;

/// Every reminder that is still of use on [today], soonest first. That includes
/// days that have passed, so that one that is on the screen, or comes late, is
/// only taken away when its bills are settled.
///
/// [end] is the first day nobody can plan for yet.
List<PlannedReminder> planReminders({
  required List<ReminderBill> bills,
  required List<Period> toSetUp,
  required ReminderSettings settings,
  required Day today,
  required Day end,
}) {
  if (!settings.isOn) return const [];
  final byDay = <Day, List<ReminderBill>>{};
  for (final bill in bills) {
    final due = bill.dueDate;
    if (due == null ||
        !bill.isOpen ||
        bill.reminder == BillReminder.off ||
        due < today) {
      continue;
    }
    var before = settings.daysBefore;
    if (bill.isAutomatic) {
      // On the day itself it is too late to put money in the account.
      before = {
        for (final days in before)
          if (days > 0) days,
      };
      if (before.isEmpty) before = const {1};
    }
    for (final days in before) {
      (byDay[due.addDays(-days)] ??= []).add(bill);
    }
  }
  final monthOf = <Day, Period>{
    if (settings.newMonth)
      for (final month in toSetUp)
        // A week later the Month screen has asked often enough.
        if (month.start.addDays(6) >= today) month.start: month,
  };
  final days = {...byDay.keys, ...monthOf.keys}.toList()..sort();
  final planned = <PlannedReminder>[];
  for (final day in days.take(_mostReminders - 1)) {
    final due = byDay[day] ?? <ReminderBill>[]
      ..sort((a, b) {
        final dates = a.dueDate!.compareTo(b.dueDate!);
        if (dates != 0) return dates;
        final names = a.name.compareTo(b.name);
        return names != 0 ? names : a.seriesId.compareTo(b.seriesId);
      });
    planned.add(
      PlannedReminder(
        day: day,
        until: due.isEmpty ? day.addDays(6) : due.last.dueDate!,
        bills: due,
        toSetUp: monthOf[day],
      ),
    );
  }
  if (planned.isEmpty) return planned;
  // Says so, instead of going quiet. A bill that was saved further ahead does
  // not put it off, because the months before it are not planned.
  final taken = {for (final reminder in planned) reminder.day};
  var notice = days.length > planned.length ? planned.last.day.addDays(1) : end;
  while (taken.contains(notice)) {
    notice = notice.addDays(1);
  }
  return [
    ...planned,
    PlannedReminder(
      day: notice,
      until: notice.addDays(30),
      bills: const [],
      isLast: true,
    ),
  ]..sort((a, b) => a.day.compareTo(b.day));
}
