import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/ledger_store.dart';
import '../../state/providers.dart';
import '../../ui/empty_state.dart';

/// Waits until the month of a sheet is read, which takes a moment when the sheet
/// comes back after a lock. The sheet keeps the month as it was then, also if
/// midnight passes or another month is shown meanwhile.
class MonthOfSheet extends ConsumerStatefulWidget {
  const MonthOfSheet({required this.monthId, required this.builder, super.key});

  /// Null for the month being shown.
  final String? monthId;
  final Widget Function(MonthData data) builder;

  @override
  ConsumerState<MonthOfSheet> createState() => _MonthOfSheetState();
}

class _MonthOfSheetState extends ConsumerState<MonthOfSheet> {
  MonthData? _data;

  @override
  Widget build(BuildContext context) {
    if (_data case final data?) return widget.builder(data);
    final period = ref.watch(periodOfPageProvider(widget.monthId));
    final month = ref.watch(monthDataProvider(period));
    if (month.value case final data?) return widget.builder(_data = data);
    return month.hasError
        ? ReadFailed(onRetry: () => ref.invalidate(monthDataProvider(period)))
        : const SizedBox(height: 200);
  }
}
