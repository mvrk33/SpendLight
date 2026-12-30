import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/db/database_home.dart';
import '../domain/reminder_plan.dart';
import '../l10n/app_localizations.dart';
import '../state/month_starter.dart';
import '../state/providers.dart';
import '../state/reminders.dart';
import '../state/updates.dart';

/// Keeps the phone's reminders the same as the plan, and opens the right page
/// when one is tapped. It sits above every page, because a bill can change on
/// any of them.
class ReminderKeeper extends ConsumerStatefulWidget {
  const ReminderKeeper({required this.router, required this.child, super.key});

  final GoRouter router;
  final Widget child;

  @override
  ConsumerState<ReminderKeeper> createState() => _ReminderKeeperState();
}

class _ReminderKeeperState extends ConsumerState<ReminderKeeper> {
  late final AppLifecycleListener _lifecycle;

  /// What the phone was told last, to leave it alone when nothing changed.
  Object? _told;

  /// Waits until the app is unlocked.
  String? _tap;

  @override
  void initState() {
    super.initState();
    ref.read(reminderSchedulerProvider).onTap = _takeTap;
    // A tap that was not followed by unlocking the app is forgotten.
    _lifecycle = AppLifecycleListener(onHide: () => _tap = null);
    widget.router.routerDelegate.addListener(_followSoon);
    _takeTap();
  }

  @override
  void dispose() {
    widget.router.routerDelegate.removeListener(_followSoon);
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _takeTap() async {
    try {
      final tap = await ref.read(reminderSchedulerProvider).takeTap();
      if (tap == null || tap.isEmpty || !mounted) return;
      _tap = tap;
      ref.read(hasBegunProvider.notifier).set();
      _follow();
    } on Object {
      // The app has opened. That is most of what a tap is for.
    }
  }

  /// The first page has just been put there, in the middle of a frame.
  void _followSoon() {
    if (_tap == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _follow();
    });
  }

  bool get _hasPage =>
      widget.router.routerDelegate.currentConfiguration.matches.isNotEmpty;

  Future<void> _follow() async {
    // Right after the start there is no page yet. Without one below it, the next
    // one could never be closed.
    if (!_hasPage) return;
    final tap = _tap;
    final isOpen =
        ref.read(openResultProvider).value is DatabaseOpened &&
        ref.read(needsSetupProvider).value == false;
    // The page that opens needs to know when months start.
    final calendar = isOpen ? ref.read(calendarProvider).value : null;
    if (tap == null || calendar == null) return;
    _tap = null;
    final today = ref.read(todayProvider);
    final offset = monthOffsetOf(tap, calendar, today);
    if (offset == null) return;
    ref.read(monthOffsetProvider.notifier).show(offset);
    final period = calendar.step(calendar.containing(today), offset);
    // A reminder of a new month can be what opens the app in it.
    await ref.read(monthStarterProvider).startIfNew();
    if (!mounted) return;
    final data = await ref.read(ledgerStoreProvider).month(period, calendar);
    if (!mounted) return;
    // The bills of a month that was not started are offered for copying.
    final page = data.needsSetup ? '/new-month?month=${period.id}' : '/bills';
    // Something may be half typed in what is open. It waits below.
    final open = widget.router.routerDelegate.currentConfiguration.matches;
    if (open.length > 1) {
      // The one that sets up a month waits there with what was typed for it. A
      // second one above it would save the same bills once more.
      if (open.any(
        (match) =>
            match is ImperativeRouteMatch &&
            '${match.matches.uri}' == page &&
            data.needsSetup,
      )) {
        return;
      }
      if ('${widget.router.state.uri}' != page) {
        unawaited(widget.router.push(page));
      }
      return;
    }
    widget.router.go('/month');
    // Once the month is there to go back to.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(widget.router.push(page));
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  Future<void> _tell(List<PlannedReminder> plan) async {
    final scheduler = ref.read(reminderSchedulerProvider);
    final texts = Texts.of(context);
    final settings =
        ref.read(reminderSettingsProvider).value ?? const ReminderSettings();
    final calendar = ref.read(calendarProvider).value;
    final notes = plan.isEmpty || calendar == null
        ? null
        : [
            for (final reminder in plan)
              noteFor(
                context,
                reminder,
                detail: settings.detail,
                format: ref.read(moneyFormatProvider),
                calendar: calendar,
              ),
          ];
    final all = notes == null
        ? ''
        : [
            texts.reminders,
            settings.minuteOfDay,
            for (final n in notes) '${n.id} ${n.until} ${n.title} ${n.text}',
          ].join('\n');
    if (all == _told) return;
    _told = all;
    try {
      if (notes == null) {
        await scheduler.clear();
      } else {
        await scheduler.replace(
          notes,
          minuteOfDay: settings.minuteOfDay,
          channel: texts.reminders,
          hidden: texts.reminderHidden,
        );
      }
    } on Object {
      // Tried again with the next change, or when the app starts.
      if (_told == all) _told = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Everything a tap has to wait for. Looked at again after each change,
    // because one of them can be ready before anybody listens to it.
    if (ref.watch(openResultProvider).value is DatabaseOpened) {
      ref
        ..watch(needsSetupProvider)
        ..watch(calendarProvider);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _follow();
      });
    }
    // Another language changes every reminder.
    Texts.of(context);
    // Names or amounts that were hidden must also go from what is planned.
    ref.watch(moneyFormatProvider);
    final plan = ref.watch(reminderPlanProvider);
    if (plan != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _tell(plan);
      });
    }
    return widget.child;
  }
}
