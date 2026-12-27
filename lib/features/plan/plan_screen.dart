import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/empty_state.dart';
import '../../ui/sheet.dart';

class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(texts.tabPlan),
        actions: const [SettingsButton(), SizedBox(width: 4)],
      ),
      body: EmptyState(title: texts.planEmptyTitle, body: texts.planEmptyBody),
    );
  }
}
