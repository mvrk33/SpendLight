import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/empty_state.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return EmptyState(
      title: texts.insightsEmptyTitle,
      body: texts.insightsEmptyBody,
    );
  }
}
