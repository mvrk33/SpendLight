import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/pay_bill.dart';
import '../../state/providers.dart';
import '../../ui/icons.dart';
import '../../ui/sheet.dart';
import 'salary_arrived.dart';
import 'sheet_parts.dart';

class SalaryStatusSheet extends ConsumerStatefulWidget {
  const SalaryStatusSheet({super.key});

  @override
  ConsumerState<SalaryStatusSheet> createState() => _SalaryStatusSheetState();
}

class _SalaryStatusSheetState extends ConsumerState<SalaryStatusSheet>
    with SavesOnce {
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
    await saveSalaryState(
      ScaffoldMessenger.of(context),
      Texts.of(context),
      ref.read(ledgerStoreProvider),
      _data!,
      state,
      receivedAt: receivedAt,
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    if (_data == null) return const SizedBox(height: 200);
    return SheetBody(
      title: texts.salaryStatus,
      children: [
        SheetGroup(
          children: [
            for (final (value, icon, title, hint) in [
              (SalaryState.received, AppIcon.wallet, texts.salaryArrived, null),
              (
                SalaryState.expected,
                AppIcon.history,
                texts.salaryWaiting,
                texts.salaryWaitingHint,
              ),
              (
                SalaryState.late,
                AppIcon.calendar,
                texts.salaryLate,
                texts.salaryLateHint,
              ),
            ])
              AnswerRow(
                icon: icon,
                text: title,
                details: hint,
                isChosen: value == _before,
                onTap: isSaving ? null : () => _tapped(value),
              ),
          ],
        ),
        ?saveError,
      ],
    );
  }
}
