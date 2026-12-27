import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../ui/sheet.dart';

class SalaryStatusSheet extends ConsumerWidget {
  const SalaryStatusSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final state = ref.watch(shownMonthProvider).value?.salaryState;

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
              selected: value == state,
              title: Text(title, style: styles.bodyLarge),
              subtitle: hint == null
                  ? null
                  : Text(hint, style: styles.labelMedium),
              trailing: value == state ? const Icon(Icons.check) : null,
              onTap: () async {
                await ref
                    .read(ledgerStoreProvider)
                    .setSalaryState(
                      value,
                      period: ref.read(shownPeriodProvider),
                    );
                if (context.mounted) Navigator.pop(context);
              },
            ),
        ],
      ),
    );
  }
}
