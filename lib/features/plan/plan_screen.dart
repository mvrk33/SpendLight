import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/empty_state.dart';

class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return EmptyState(title: texts.planEmptyTitle, body: texts.planEmptyBody);
  }
}
