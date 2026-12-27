import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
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
  late final _before =
      ref.read(shownMonthProvider).value?.salaryState ?? SalaryState.expected;

  Future<void> _set(SalaryState state) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(ledgerStoreProvider);
    await store.setSalaryState(state, period: _period);
    if (state != _before) {
      showUndo(
        messenger,
        texts,
        texts.salaryStatusSaved,
        () => store.setSalaryState(_before, period: _period),
      );
    }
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
              onTap: () => saveOnce(() => _set(value)),
            ),
          saveError,
        ],
      ),
    );
  }
}
