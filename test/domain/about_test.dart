import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/about.dart';

void main() {
  test('the version is the same everywhere', () {
    final line = File('pubspec.yaml')
        .readAsLinesSync()
        .firstWhere((line) => line.startsWith('version:'));
    expect(line, startsWith('version: $appVersion+'));
  });

  test('pages that the app links to exist', () {
    for (final url in [privacyUrl, securityUrl]) {
      final path = url.replaceFirst('$sourceUrl/blob/main/', '');
      expect(File(path).existsSync(), isTrue, reason: url);
    }
  });
}
