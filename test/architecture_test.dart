import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Keeps the layers apart. See docs/architecture.md.
void main() {
  final imports = <({String file, String target})>[
    for (final file in Directory('lib').listSync(recursive: true))
      if (file is File &&
          file.path.endsWith('.dart') &&
          !file.path.endsWith('.g.dart') &&
          !file.path.contains('l10n'))
        for (final match in RegExp(
          r'''^(?:import|export) '([^']+)';?''',
          multiLine: true,
        ).allMatches(file.readAsStringSync()))
          (
            file: file.path.replaceAll(r'\', '/'),
            target: match.group(1)!.startsWith(RegExp('package:|dart:'))
                ? match.group(1)!
                : Uri.parse(file.path.replaceAll(r'\', '/'))
                      .resolve(match.group(1)!)
                      .path,
          ),
  ];

  void expectNone(bool Function(String file, String target) broken) {
    expect([
      for (final i in imports)
        if (broken(i.file, i.target)) '${i.file} imports ${i.target}',
    ], isEmpty);
  }

  test('there is something to check', () => expect(imports, isNotEmpty));

  test('money rules depend on nothing but Dart', () {
    expectNone(
      (file, target) =>
          file.startsWith('lib/domain/') &&
          !target.startsWith('lib/domain/') &&
          !target.startsWith('dart:'),
    );
  });

  test('features never import each other', () {
    String? feature(String path) =>
        RegExp('^lib/features/([^/]+)/').firstMatch(path)?.group(1);
    expectNone(
      (file, target) =>
          feature(file) != null &&
          feature(target) != null &&
          feature(file) != feature(target),
    );
  });

  test('stores and shared widgets do not reach up into screens', () {
    expectNone(
      (file, target) =>
          (file.startsWith('lib/data/') &&
              RegExp('^lib/(ui|state|features)/').hasMatch(target)) ||
          (file.startsWith('lib/ui/') &&
              RegExp('^lib/(data|state|features)/').hasMatch(target)),
    );
  });

  test('nothing below the app layer imports it', () {
    expectNone(
      (file, target) =>
          target.startsWith('lib/app/') &&
          !file.startsWith('lib/app/') &&
          file != 'lib/main.dart',
    );
  });

  test('Google and Firebase stay inside the backup folder', () {
    expectNone(
      (file, target) =>
          RegExp('package:(firebase|cloud_firestore|google_sign_in)')
              .hasMatch(target) &&
          !file.startsWith('lib/data/backup/'),
    );
  });

  test('nothing but the cloud backup and updates can reach the internet', () {
    const allowed = ['lib/data/backup/cloud/', 'lib/data/updates/'];
    final network = RegExp(
      r'\b(HttpClient|WebSocket|RawSocket|SecureSocket|Socket|NetworkImage)\b|Image\.network',
    );
    expect([
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File &&
            file.path.endsWith('.dart') &&
            !allowed.any(file.path.replaceAll(r'\', '/').startsWith) &&
            network.hasMatch(file.readAsStringSync()))
          file.path,
    ], isEmpty);
    expectNone((_, target) => target.startsWith('package:http'));
  });

  test('no certificate is ever trusted that the phone does not trust', () {
    final weaker = RegExp(
      r'\b(badCertificateCallback|onBadCertificate|SecurityContext|HttpOverrides)\b',
    );
    expect([
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File &&
            file.path.endsWith('.dart') &&
            weaker.hasMatch(file.readAsStringSync()))
          file.path,
    ], isEmpty);
  });

  test('screens use the current Material package', () {
    expectNone(
      (_, target) =>
          target == 'package:flutter/material.dart' ||
          target == 'package:flutter/cupertino.dart',
    );
  });

  test('no ads, analytics or crash reporting packages', () {
    final lock = File('pubspec.lock').readAsStringSync();
    for (final name in [
      'google_mobile_ads',
      'firebase_analytics',
      'firebase_crashlytics',
      'sentry',
      'mixpanel_flutter',
      'amplitude_flutter',
    ]) {
      expect(lock.contains('\n  $name:'), isFalse, reason: name);
    }
  });

  test('keyboards are asked not to learn names and notes', () {
    // Text only. Amounts have a keyboard of numbers.
    final open = RegExp(r'\b(TextFormField|TextField)\(');
    expect(
      [
        for (final file in Directory('lib/features').listSync(recursive: true))
          if (file is File && file.path.endsWith('.dart'))
            if (file.readAsStringSync() case final text
                when open.allMatches(text).length >
                    'enableIMEPersonalizedLearning: false'
                        .allMatches(text)
                        .length)
              file.path.replaceAll(r'\', '/'),
      ],
      [
        // Only the word that has to be typed, and the code of a colour.
        'lib/features/erase/erase_screen.dart',
        'lib/features/settings/colour_screen.dart',
      ],
    );
  });
}
