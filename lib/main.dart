import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';

void main() {
  runApp(
    ProviderScope(
      // A wrong key or a failed upgrade must be shown at once, not retried.
      retry: (count, error) => null,
      child: const SpendlightApp(),
    ),
  );
}
