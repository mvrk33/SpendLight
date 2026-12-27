import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';

void main() {
  // The packages bring their own. This one is built into the database library.
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'SQLite3 Multiple Ciphers',
    ], await rootBundle.loadString('assets/licences/sqlite3mc.txt'));
  });
  runApp(
    ProviderScope(
      // A wrong key or a failed upgrade must be shown at once, not retried.
      retry: (count, error) => null,
      child: const SpendlightApp(),
    ),
  );
}
