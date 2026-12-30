import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/db/database_home.dart';
import '../state/cloud.dart';
import '../state/files.dart';
import '../state/providers.dart';
import '../state/updates.dart';

/// What nobody has to ask for: forgetting what was removed long ago, making a
/// cloud backup when one is due, and looking for an update once a day. The last
/// two only if the user wants them. It sits above every page, because it does not
/// matter which one is open.
class Housekeeper extends ConsumerStatefulWidget {
  const Housekeeper({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<Housekeeper> createState() => _HousekeeperState();
}

class _HousekeeperState extends ConsumerState<Housekeeper> {
  /// Opening the app and typing an expense come first.
  static const _wait = Duration(seconds: 8);
  static const _keptFor = Duration(days: 30);

  late final AppLifecycleListener _lifecycle;
  Timer? _timer;
  var _isOpen = false;
  var _isTidy = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _timer?.cancel(),
      onShow: _soon,
    );
    // Before a file can be picked. A readable copy may be left from last time.
    ref.read(fileExchangeProvider).clean().ignore();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _soon() {
    _timer?.cancel();
    if (!_isOpen) return;
    if (_isTidy &&
        ref.read(cloudBackupProvider) == null &&
        ref.read(updatesProvider) is UpdatesOff) {
      return;
    }
    _timer = Timer(_wait, () => _work().ignore());
  }

  /// Nothing here is worth disturbing anybody for. What goes wrong with a backup
  /// is kept by its provider.
  Future<void> _work() async {
    if (!mounted || !_isOpen) return;
    final cloud = ref.read(cloudProvider.notifier);
    // Nothing here waits for it, and it waits for nothing: a backup can take
    // minutes.
    ref.read(updatesProvider.notifier).lookIfDue().ignore();
    if (!_isTidy) {
      _isTidy = true;
      final database = ref.read(databaseProvider);
      try {
        await database.forgetRemoved(DateTime.now().subtract(_keptFor));
        // Listing them deletes the old ones.
        await (await ref.read(safetyCopyProvider.future)).list();
      } on Object catch (_) {
        // The next start tries again.
      }
    }
    await cloud.saveIfDue();
    await cloud.lookIfDue();
  }

  @override
  Widget build(BuildContext context) {
    final isOpen =
        ref.watch(openResultProvider).value is DatabaseOpened &&
        ref.watch(needsSetupProvider).value == false;
    if (isOpen != _isOpen) {
      _isOpen = isOpen;
      _soon();
    }
    // Kept up to date even while no page shows them.
    ref
      ..listen(cloudProvider, (_, _) {})
      ..listen(updatesProvider, (_, _) {});
    return widget.child;
  }
}
