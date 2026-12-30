import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/quick_add_app.dart';
import 'app/receipt_answer.dart';

void main() {
  _keepQuiet();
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
      (['ONNX Runtime'], 'onnxruntime'),
      (['PP-OCRv6'], 'ppocr'),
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

/// The small sheet over the home screen, see QuickAddActivity. It runs apart from
/// the app and never opens the database.
@pragma('vm:entry-point')
void quickAdd() {
  _keepQuiet();
  runApp(const QuickAddApp());
}

/// Understands a shared receipt while the app is closed, see ReceiptService.
@pragma('vm:entry-point')
void receipt() {
  _keepQuiet();
  answerReceipt();
}

void _keepQuiet() {
  if (!kReleaseMode) return;
  // The phone's log is open to more than this app, and an error of the
  // database quotes what was being saved.
  FlutterError.onError = (details) =>
      _logQuietly(details.exception, details.stack);
  PlatformDispatcher.instance.onError = (error, stack) {
    _logQuietly(error, stack);
    return true;
  };
}

void _logQuietly(Object error, StackTrace? stack) =>
    debugPrint('${error.runtimeType}\n${stack ?? ''}');
