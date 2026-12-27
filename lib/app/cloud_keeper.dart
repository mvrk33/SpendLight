import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/db/database_home.dart';
import '../state/cloud.dart';
import '../state/providers.dart';

/// Makes a cloud backup when one is due, a moment after the app was opened. It
/// sits above every page, because it does not matter which one is open.
class CloudKeeper extends ConsumerStatefulWidget {
  const CloudKeeper({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<CloudKeeper> createState() => _CloudKeeperState();
}

class _CloudKeeperState extends ConsumerState<CloudKeeper> {
  /// Opening the app and typing an expense come first.
  static const _wait = Duration(seconds: 8);

  late final AppLifecycleListener _lifecycle;
  Timer? _timer;
  var _isOpen = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _timer?.cancel(),
      onShow: _soon,
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _soon() {
    _timer?.cancel();
    if (!_isOpen || ref.read(cloudBackupProvider) == null) return;
    _timer = Timer(_wait, () {
      if (mounted && _isOpen) {
        // What goes wrong is kept there.
        unawaited(
          ref.read(cloudProvider.notifier).saveIfDue().catchError((_) {}),
        );
      }
    });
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
    // Kept up to date even while no page shows it.
    ref.listen(cloudProvider, (_, _) {});
    return widget.child;
  }
}
