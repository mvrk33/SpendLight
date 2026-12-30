import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/db/database_home.dart';
import '../l10n/app_localizations.dart';
import '../state/goals.dart';
import '../state/month_starter.dart';
import '../state/providers.dart';
import '../ui/dates.dart';
import '../ui/sheet.dart';

/// Starts each new month once the app is open and unlocked in it.
class MonthKeeper extends ConsumerStatefulWidget {
  const MonthKeeper({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<MonthKeeper> createState() => _MonthKeeperState();
}

class _MonthKeeperState extends ConsumerState<MonthKeeper> {
  /// The database and month that were looked at last.
  (Object, String)? _looked;

  Future<void> _start() async {
    try {
      final starter = ref.read(monthStarterProvider);
      final begun = await starter.startIfNew();
      if (begun == null || begun.start.added == 0 || !mounted) return;
      final texts = Texts.of(context);
      showUndo(
        ScaffoldMessenger.of(context),
        texts,
        texts.monthStarted(
          begun.start.added,
          shortMonthName(context, begun.period),
        ),
        () => starter.undo(begun.start, begun.period),
      );
    } on Object {
      // Home then offers to set up the month, as without this.
    }
  }

  @override
  Widget build(BuildContext context) {
    final opened = ref.watch(openResultProvider).value;
    final isReady =
        opened is DatabaseOpened &&
        ref.watch(needsSetupProvider).value == false &&
        ref.watch(calendarProvider).hasValue &&
        (ref.watch(monthStartsProvider).value?.isAuto ?? false);
    if (isReady) {
      final now = (opened, ref.watch(currentPeriodProvider).id);
      if (now != _looked) {
        _looked = now;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _start().ignore();
        });
      }
    } else {
      _looked = null;
    }
    return widget.child;
  }
}
