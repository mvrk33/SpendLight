import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../ui/dates.dart';
import '../../ui/sheet.dart';

/// Decides what happens to the money the month before had left, or was short.
class CarrySheet extends ConsumerWidget {
  const CarrySheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final data = ref.watch(shownMonthProvider).value;
    final left = data?.undecidedCarry(ref.watch(todayProvider));
    if (data == null || left == null) return const SizedBox(height: 120);
    final amount = ref.watch(moneyFormatProvider)(left.abs());
    final before = shortMonthName(context, data.previous!.period);
    final month = shortMonthName(context, data.period);

    Future<void> decide(int carryIn) async {
      await ref
          .read(ledgerStoreProvider)
          .decideCarry(data.period, decidedOn: left, carryIn: carryIn);
      if (context.mounted) Navigator.pop(context);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetTitle(
            left > 0
                ? texts.endedLeft(before, amount)
                : texts.endedOver(before, amount),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => decide(left),
            child: Text(
              left > 0 ? texts.carryLeft(month) : texts.carryOver(month),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(onPressed: () => decide(0), child: Text(texts.carryFresh)),
        ],
      ),
    );
  }
}
