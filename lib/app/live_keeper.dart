import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/live/live_spending.dart';
import '../data/stores/settings_store.dart';
import '../domain/live_spending.dart';
import '../l10n/app_localizations.dart';
import '../state/live_spending.dart';
import '../state/providers.dart';

/// Keeps the live notification the same as the data, and notices when it has
/// ended outside of the app. It never starts one: that is `LiveActions.start`,
/// after a tap. It sits above every page, because an expense can be added and
/// amounts hidden on any of them.
class LiveKeeper extends ConsumerStatefulWidget {
  const LiveKeeper({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<LiveKeeper> createState() => _LiveKeeperState();
}

class _LiveKeeperState extends ConsumerState<LiveKeeper> {
  late final AppLifecycleListener _lifecycle;

  /// What the phone was told last, to leave it alone when nothing changed.
  String? _told;

  @override
  void initState() {
    super.initState();
    ref.read(liveSpendingProvider)?.listen(_askAgain);
    // It can have been swiped away or blocked meanwhile.
    _lifecycle = AppLifecycleListener(onShow: _askAgain);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _askAgain() {
    if (mounted) setState(() => _told = null);
  }

  Future<void> _tell(LivePlan plan) async {
    final phone = ref.read(liveSpendingProvider);
    if (phone == null) return;
    final note = switch (plan) {
      NothingLive() => null,
      LiveNow(:final state) => liveNote(
        Texts.of(context),
        state,
        ref.read(moneyFormatProvider),
      ),
    };
    final all = switch (plan) {
      NothingLive(:final overId) => 'nothing $overId',
      LiveNow() => note!.toJson(),
    };
    if (all == _told) return;
    _told = all;
    final store = ref.read(settingsStoreProvider);
    switch (plan) {
      case NothingLive(:final overId):
        await _takeBack(phone);
        if (overId != null) await _forget(store, overId);
      case LiveNow(:final state):
        try {
          if (await phone.update(note!)) return;
        } on Object {
          // Until the next try it would go on showing what was true before, and
          // it must not come back later by itself.
          await _takeBack(phone);
        }
        await _forget(store, state.id);
    }
  }

  Future<void> _takeBack(LiveSpending phone) async {
    try {
      await phone.end();
    } on Object {
      // Tried again when the app comes back.
      _told = null;
    }
  }

  Future<void> _forget(SettingsStore store, int id) async {
    try {
      await store.endLive(id);
    } on Object {
      // The app may have been locked meanwhile.
      _told = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(liveSpendingProvider) == null) return widget.child;
    ref.watch(moneyFormatProvider);
    // Another language changes every word.
    Texts.of(context);
    final plan = ref.watch(livePlanProvider);
    if (plan != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _tell(plan).ignore();
      });
    }
    return widget.child;
  }
}
