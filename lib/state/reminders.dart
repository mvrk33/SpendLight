import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/db/database_home.dart';
import '../data/reminders/reminder_scheduler.dart';
import '../data/stores/ledger_store.dart';
import '../domain/calendar.dart';
import '../domain/reminder_plan.dart';
import '../l10n/app_localizations.dart';
import '../ui/dates.dart';
import '../ui/money_format.dart';
import 'providers.dart';

/// Null until the user has decided.
final reminderSettingsProvider = StreamProvider<ReminderSettings?>(
  (ref) => ref.watch(settingsStoreProvider).watchReminders(),
);

/// Whether the phone lets reminders through. Asked again whenever the app comes
/// back, because this is changed in the phone's settings.
final reminderStatusProvider = FutureProvider<ReminderStatus>((ref) async {
  final listener = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(listener.dispose);
  return ref.watch(reminderSchedulerProvider).status();
});

final reminderInputProvider = StreamProvider.autoDispose<ReminderInput>((ref) {
  final calendar = ref.watch(calendarProvider).value;
  if (calendar == null) return const Stream.empty();
  return ref
      .watch(ledgerStoreProvider)
      .watchReminders(ref.watch(todayProvider), calendar);
});

/// What the phone should remind of. Null means that this is not known right
/// now, such as while the app is locked, and that nothing may change.
final reminderPlanProvider = Provider.autoDispose<List<PlannedReminder>?>((
  ref,
) {
  if (ref.watch(openResultProvider).value is! DatabaseOpened) return null;
  final needsSetup = ref.watch(needsSetupProvider).value;
  if (needsSetup == null) return null;
  if (needsSetup) return const [];
  final settings = ref.watch(reminderSettingsProvider);
  if (!settings.hasValue) return null;
  if (!(settings.value?.isOn ?? false)) return const [];
  final isAllowed = ref.watch(reminderStatusProvider).value?.allowed;
  final input = ref.watch(reminderInputProvider).value;
  if (isAllowed == null || input == null) return null;
  // Nothing is stored outside the database for reminders that cannot come.
  if (!isAllowed) return const [];
  return input.plan(settings.value!, ref.watch(todayProvider));
});

/// Puts a planned reminder into words. Always with dates: it may come late.
ReminderNote noteFor(
  BuildContext context,
  PlannedReminder reminder, {
  required ReminderDetail detail,
  required MoneyFormat format,
  required MonthCalendar calendar,
}) {
  final texts = Texts.of(context);
  final bills = reminder.bills;
  final month = reminder.toSetUp;
  final String title;
  final body = <String>[];
  if (reminder.isLast) {
    title = texts.reminderLast;
    body.add(texts.reminderLastBody);
  } else if (bills.isEmpty) {
    title = texts.setUpMonth(shortMonthName(context, month!));
    body.add(texts.reminderSetUpBody);
  } else {
    final dates = {for (final bill in bills) bill.dueDate!};
    title = dates.length == 1
        ? texts.reminderDue(bills.length, shortDate(context, dates.single))
        : texts.reminderDueSeveral(
            bills.length,
            shortDate(context, bills.first.dueDate!),
            shortDate(context, bills.last.dueDate!),
          );
    if (detail == ReminderDetail.count) {
      body.add(texts.reminderOpen);
    } else {
      const most = 6;
      final showAmounts = detail == ReminderDetail.amounts && !format.isHidden;
      body.add(
        [
          for (final bill in bills.take(most))
            showAmounts ? '${bill.name} ${format(bill.planned)}' : bill.name,
          if (bills.length > most) texts.reminderMore(bills.length - most),
        ].join(', '),
      );
    }
    final automatic = bills.where((b) => b.isAutomatic).length;
    if (automatic > 0) body.add(texts.reminderAutomatic(automatic));
    if (month != null) {
      body.add(texts.reminderAlsoSetUp(shortMonthName(context, month)));
    }
  }
  final opens = bills.isNotEmpty
      ? calendar.containing(bills.first.dueDate!)
      : month ?? calendar.containing(reminder.day);
  return ReminderNote(
    id: reminder.id,
    day: '${reminder.day}',
    until: '${reminder.until}',
    title: title,
    text: body.join('\n'),
    open: 'bills/${opens.id}',
  );
}

/// The month a tapped reminder is about. Any other app can send one, so
/// anything but a month close by is ignored.
int? monthOffsetOf(String tap, MonthCalendar calendar, Day today) {
  final id = RegExp(r'^bills/(\d{4}-\d{2})$').firstMatch(tap)?.group(1);
  if (id == null) return null;
  final now = calendar.containing(today);
  for (var offset = -1; offset <= MonthOffsetNotifier.furthestAhead; offset++) {
    if (calendar.step(now, offset).id == id) return offset;
  }
  return null;
}
