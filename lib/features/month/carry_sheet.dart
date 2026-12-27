import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/ledger_store.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../ui/dates.dart';
import '../../ui/money_format.dart';
import '../../ui/sheet.dart';

/// "March ended with 2,000 left", in the words that fit.
String carrySentence(
  BuildContext context,
  MonthData data,
  int left,
  MoneyFormat format,
) {
  final texts = Texts.of(context);
  final month = shortMonthName(context, data.previous!.period);
  final amount = format(left.abs());
  final changed = data.carryDecidedOn != null;
  if (left == 0) return texts.endedEven(month);
  if (left > 0) {
    return changed
        ? texts.carryChangedLeft(month, amount)
        : texts.endedLeft(month, amount);
  }
  return changed
      ? texts.carryChangedOver(month, amount)
      : texts.endedOver(month, amount);
}

/// Decides what happens to the money the month before had left, or was short.
class CarrySheet extends ConsumerStatefulWidget {
  const CarrySheet({super.key});

  @override
  ConsumerState<CarrySheet> createState() => _CarrySheetState();
}

class _CarrySheetState extends ConsumerState<CarrySheet> with SavesOnce {
  // As it was when this was opened, so it does not change while closing.
  late final _data = ref.read(shownMonthProvider).value;
  late final _left = _data?.undecidedCarry(ref.read(todayProvider));

  Future<void> _decide(MonthData data, int left, int carryIn) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(ledgerStoreProvider);
    await store.decideCarry(data.period, decidedOn: left, carryIn: carryIn);
    showUndo(
      messenger,
      texts,
      texts.choiceSaved,
      () => store.decideCarry(
        data.period,
        decidedOn: data.carryDecidedOn,
        carryIn: data.carryIn,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final data = _data;
    final left = _left;
    if (data == null || left == null) return const SizedBox(height: 120);
    final month = shortMonthName(context, data.period);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          SheetTitle(
            carrySentence(context, data, left, ref.watch(moneyFormatProvider)),
          ),
          FilledButton(
            onPressed: isSaving
                ? null
                : () => saveOnce(() => _decide(data, left, left)),
            child: Text(
              left == 0
                  ? texts.carryNothing(month)
                  : left > 0
                  ? texts.carryLeft(month)
                  : texts.carryOver(month),
            ),
          ),
          if (left != 0)
            TextButton(
              onPressed: isSaving
                  ? null
                  : () => saveOnce(() => _decide(data, left, 0)),
              child: Text(texts.carryFresh),
            ),
          saveError,
        ],
      ),
    );
  }
}
