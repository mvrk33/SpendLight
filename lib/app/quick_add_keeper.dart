import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/db/database_home.dart';
import '../domain/quick_entry.dart';
import '../l10n/app_localizations.dart';
import '../state/layout.dart';
import '../state/lock.dart';
import '../state/providers.dart';
import '../state/quick_add.dart';
import '../ui/sheet.dart';

/// Tells the widget what it may add by itself, and saves what was added there as
/// soon as the app is open. It sits above every page, because all of it can
/// change on any of them.
class QuickAddKeeper extends ConsumerStatefulWidget {
  const QuickAddKeeper({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<QuickAddKeeper> createState() => _QuickAddKeeperState();
}

class _QuickAddKeeperState extends ConsumerState<QuickAddKeeper> {
  late final AppLifecycleListener _lifecycle;

  /// What the phone was told last, to leave it alone when nothing changed.
  String? _told;

  /// What came in while another app was in front, such as several receipts that
  /// were shared. It is said once, when the user is back.
  Taken? _unseen;

  /// Whether the open database has been given what waited for it.
  Object? _servedDatabase;

  @override
  void initState() {
    super.initState();
    ref.read(quickAddProvider)?.listen(() => _take().ignore());
    _lifecycle = AppLifecycleListener(onResume: () => _take().ignore());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  bool get _isReady =>
      ref.read(openResultProvider).value is DatabaseOpened &&
      ref.read(mayTellPhoneProvider) == true;

  Future<void> _take() async {
    if (!mounted || !_isReady) return;
    final taker = ref.read(quickTakerProvider);
    final now = await taker.takeAll();
    // Not before: another one may have come in meanwhile.
    final taken = takenTogether(_unseen, now);
    _unseen = null;
    if (taken.added.isEmpty &&
        taken.ticked.isEmpty &&
        taken.known == 0 &&
        taken.lost == 0) {
      return;
    }
    final phase = WidgetsBinding.instance.lifecycleState;
    if (phase != null && phase != AppLifecycleState.resumed) {
      _unseen = taken;
      return;
    }
    // The page that says so may be on its way.
    await WidgetsBinding.instance.endOfFrame;
    if (mounted && _isReady) showTaken(context, taker, taken);
  }

  Future<void> _tell(QuickPlan plan) async {
    final phone = ref.read(quickAddProvider);
    if (phone == null) return;
    final settings = plan.settings;
    // A new lock is a reason to draw the widget again, with the PIN first.
    final hasLock = ref.read(lockProvider).value?.hasLock ?? false;
    final all = settings == null
        ? ''
        : '$hasLock ${jsonEncode(settings.toJson())}';
    if (all == _told) return;
    _told = all;
    try {
      if (settings == null) {
        await phone.forbid();
      } else {
        await phone.allow(settings);
      }
    } on Object {
      // Something newer may have been told since.
      if (_told != all) return;
      _told = null;
      // Rather through the app than with something that is no longer right.
      if (settings != null) await phone.forbid();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(quickAddProvider) == null) return widget.child;
    final opened = ref.watch(openResultProvider).value;
    if (ref.watch(mayTellPhoneProvider) ?? false) {
      // Once the first page can be drawn, which then says what came in.
      if (ref.watch(tabLayoutProvider).hasValue &&
          !identical(opened, _servedDatabase)) {
        _servedDatabase = opened;
        WidgetsBinding.instance.addPostFrameCallback((_) => _take().ignore());
      }
      // Allowing it was about the lock that was there. A new one is strict again.
      final lock = ref.watch(lockProvider).value;
      if (lock != null &&
          !lock.hasLock &&
          (ref.watch(addWithoutPinProvider).value ?? false)) {
        ref.read(settingsStoreProvider).setAddWithoutPin(false).ignore();
      }
    }
    final plan = ref.watch(quickPlanProvider);
    if (plan != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _tell(plan).ignore();
      });
    }
    return widget.child;
  }
}

/// Says on the page what came in from the home screen, with Undo.
void showTaken(BuildContext context, QuickTaker taker, Taken taken) {
  final texts = Texts.of(context);
  final messenger = ScaffoldMessenger.of(context);
  if (taken.lost > 0) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texts.homeLost)));
  } else if (taken.added.isNotEmpty || taken.ticked.isNotEmpty) {
    showUndo(messenger, texts, _saidOf(texts, taken), () => taker.undo(taken));
  } else if (taken.known > 0) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texts.receiptKnown)));
  }
}

String _saidOf(Texts texts, Taken taken) => switch (taken.ticked) {
  [] => texts.homeTaken(taken.added.length),
  [(:final tick, :final name)] when taken.added.isEmpty =>
    tick.kind == TickKind.paid
        ? texts.billTicked(name)
        : texts.debtSettledWith(name),
  final ticked => texts.homeTakenSeveral(taken.added.length + ticked.length),
};
