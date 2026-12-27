import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/pay_bill.dart';
import '../../state/providers.dart';
import '../../ui/sheet.dart';

class SalaryStatusSheet extends ConsumerStatefulWidget {
  const SalaryStatusSheet({super.key});

  @override
  ConsumerState<SalaryStatusSheet> createState() => _SalaryStatusSheetState();
}

class _SalaryStatusSheetState extends ConsumerState<SalaryStatusSheet>
    with SavesOnce {
  late final _period = ref.read(shownPeriodProvider);
  late final _data = ref.read(shownMonthProvider).value;
  late final _before = _data?.salaryState ?? SalaryState.expected;

  Future<void> _tapped(SalaryState state) async {
    // Saying the same again must not move the moment it arrived.
    if (state == _before) return closeSheet(context);
    int? receivedAt;
    final data = _data;
    if (state == SalaryState.received && data != null) {
      final when = await whenArrived(context, data, ref.read(todayProvider));
      if (!when.go || !mounted) return;
      receivedAt = when.at;
    }
    await saveOnce(() => _set(state, receivedAt));
  }

  Future<void> _set(SalaryState state, int? receivedAt) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(ledgerStoreProvider);
    await store.setSalaryState(state, period: _period, receivedAt: receivedAt);
    showUndo(
      messenger,
      texts,
      texts.salaryStatusSaved,
      () => store.setSalaryState(
        _before,
        period: _period,
        receivedAt: _data?.salaryReceivedAt,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetTitle(texts.salaryStatus),
          for (final (value, title, hint) in [
            (SalaryState.received, texts.salaryArrived, null),
            (
              SalaryState.expected,
              texts.salaryWaiting,
              texts.salaryWaitingHint,
            ),
            (SalaryState.late, texts.salaryLate, texts.salaryLateHint),
          ])
            ListTile(
              contentPadding: EdgeInsets.zero,
              selected: value == _before,
              title: Text(title, style: styles.bodyLarge),
              subtitle: hint == null
                  ? null
                  : Text(hint, style: styles.labelMedium),
              trailing: value == _before ? const Icon(Icons.check) : null,
              onTap: isSaving ? null : () => _tapped(value),
            ),
          saveError,
        ],
      ),
    );
  }
}
