import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/ledger_store.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/pay_bill.dart';
import '../../state/providers.dart';
import '../../ui/icons.dart';
import '../../ui/palette.dart';
import '../../ui/pill_choice.dart';
import '../../ui/text_styles.dart';
import 'salary_arrived.dart';

/// Whether the salary has arrived, answered where it is asked. The sum around it
/// follows at once.
class SalaryQuestion extends ConsumerStatefulWidget {
  const SalaryQuestion({required this.data, super.key});

  final MonthData data;

  @override
  ConsumerState<SalaryQuestion> createState() => _SalaryQuestionState();
}

class _SalaryQuestionState extends ConsumerState<SalaryQuestion> {
  var _isSaving = false;

  Future<void> _choose(SalaryState state) async {
    final data = widget.data;
    // Saying the same again must not move the moment it arrived.
    if (_isSaving || state == data.salaryState) return;
    _isSaving = true;
    final messenger = ScaffoldMessenger.of(context);
    final texts = Texts.of(context);
    final store = ref.read(ledgerStoreProvider);
    try {
      int? receivedAt;
      if (state == SalaryState.received) {
        final when = await whenArrived(context, data, ref.read(todayProvider));
        if (!when.go) return;
        receivedAt = when.at;
      }
      await saveSalaryState(
        messenger,
        texts,
        store,
        data,
        state,
        receivedAt: receivedAt,
      );
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(texts.saveFailed)));
    } finally {
      _isSaving = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final state = widget.data.salaryState;
    final hint = switch (state) {
      SalaryState.received => null,
      SalaryState.expected => texts.salaryWaitingHint,
      SalaryState.late => texts.salaryLateHint,
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 14,
            children: [
              LineIcon(AppIcon.wallet, color: Palette.of(context).link),
              Expanded(child: Text(texts.salaryStatus, style: styles.rowTitle)),
            ],
          ),
          const SizedBox(height: 4),
          PillChoice(
            choices: [
              (SalaryState.received, texts.salaryIsIn),
              (SalaryState.expected, texts.salaryIsComing),
              (SalaryState.late, texts.salaryIsLate),
            ],
            chosen: state,
            onChanged: _choose,
          ),
          // Always as high, or the sheet would jump under the finger.
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 0, 6, 6),
            child: Text(hint ?? '', style: styles.rowDetail),
          ),
        ],
      ),
    );
  }
}
