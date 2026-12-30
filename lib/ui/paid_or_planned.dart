import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'pill_choice.dart';

/// The two things that can be added: what was paid, and what has to be paid.
class PaidOrPlanned extends StatelessWidget {
  const PaidOrPlanned({required this.now, required this.onChanged, super.key});

  final Adding now;

  /// Only for another one.
  final ValueChanged<Adding> onChanged;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return PillChoice<Adding>(
      choices: [
        (Adding.paid, texts.addPaid),
        (Adding.planned, texts.addPlanned),
        (Adding.received, texts.addReceived),
      ],
      chosen: now,
      onChanged: (value) {
        if (value != now) onChanged(value);
      },
    );
  }
}

/// What the button in the middle of the bar can add.
enum Adding { paid, planned, received }

/// What was typed before another one of them was chosen.
typedef BillDraft = ({String name, int amount, String? categoryId});
