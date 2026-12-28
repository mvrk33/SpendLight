import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/ledger_store.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../ui/buttons.dart';
import '../../ui/dates.dart';
import '../../ui/large_text.dart';
import '../../ui/money_text.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';
import '../../ui/balanced_text.dart';

/// Stands in the lamp until the bills of the month are known.
class SetupPrompt extends ConsumerStatefulWidget {
  const SetupPrompt({required this.data, required this.spent, super.key});

  final MonthData data;
  final int spent;

  @override
  ConsumerState<SetupPrompt> createState() => _SetupPromptState();
}

class _SetupPromptState extends ConsumerState<SetupPrompt> {
  var _isStarting = false;

  Future<void> _startEmpty() async {
    if (_isStarting) return;
    setState(() => _isStarting = true);
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final period = widget.data.period;
    final month = shortMonthName(context, period);
    final store = ref.read(ledgerStoreProvider);
    try {
      final start = await store.startMonth(period: period, copy: const []);
      showUndo(
        messenger,
        texts,
        texts.monthStarted(0, month),
        () => store.undoStart(start),
      );
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(texts.saveFailed)));
    } finally {
      if (mounted) setState(() => _isStarting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final data = widget.data;
    final isLarge = hasLargeText(context);
    final spent = ref.watch(moneyFormatProvider)(widget.spent);
    return Column(
      crossAxisAlignment: isLarge
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Balanced(
          child: Text(
            texts.setUpHint(shortMonthName(context, data.copySources.first)),
            textAlign: isLarge ? null : TextAlign.center,
            style: styles.body,
          ),
        ),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: () => context.push('/new-month'),
          child: Text(
            texts.setUpMonth(shortMonthName(context, data.period)),
            textAlign: TextAlign.center,
          ),
        ),
        LinkButton(
          texts.startEmpty,
          // In line with the words above it.
          start: isLarge ? 0 : 8,
          onPressed: _isStarting ? null : _startEmpty,
        ),
        if (widget.spent != 0)
          MoneyText(
            texts.spentSoFar(spent),
            strong: [spent],
            style: styles.bodySoft,
          ),
      ],
    );
  }
}
