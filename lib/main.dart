import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';

void main() {
  if (kReleaseMode) {
    // The phone's log is open to more than this app, and an error of the
    // database quotes what was being saved.
    FlutterError.onError = (details) =>
        _logQuietly(details.exception, details.stack);
    PlatformDispatcher.instance.onError = (error, stack) {
      _logQuietly(error, stack);
      return true;
    };
  }
  // The packages bring their own. These are built into the app.
  LicenseRegistry.addLicense(() async* {
    for (final (names, file) in const [
      (['SQLite3 Multiple Ciphers'], 'sqlite3mc'),
      (
        [
          'Anek Bangla',
          'Anek Gurmukhi',
          'Anek Gujarati',
          'Anek Tamil',
          'Anek Telugu',
          'Anek Kannada',
          'Anek Malayalam',
        ],
        'anek',
      ),
      (['Phosphor Icons'], 'phosphor'),
      (['Poppins'], 'poppins'),
      (['Fluent Emoji'], 'fluent_emoji'),
    ]) {
      yield LicenseEntryWithLineBreaks(
        names,
        await rootBundle.loadString('assets/licences/$file.txt'),
      );
    }
  });
  runApp(
    ProviderScope(
      // A wrong key or a failed upgrade must be shown at once, not retried.
      retry: (count, error) => null,
      child: const SpendlightApp(),
    ),
  );
}

void _logQuietly(Object error, StackTrace? stack) =>
    debugPrint('${error.runtimeType}\n${stack ?? ''}');
