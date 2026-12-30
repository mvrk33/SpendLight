import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/backup/cloud/cloud_backup.dart';
import 'package:spendlight/data/backup/cloud/cloud_config.dart';
import 'package:spendlight/features/files/cloud_pin_pages.dart';
import 'package:spendlight/l10n/app_localizations.dart';
import 'package:spendlight/state/cloud.dart';
import 'package:spendlight/state/providers.dart';
import 'package:spendlight/ui/languages.dart';
import 'package:spendlight/ui/palette.dart';
import 'package:spendlight/ui/scripts.dart';
import 'package:spendlight/ui/theme.dart';

import '../../tool/preview/stage.dart' show loadFonts;
import '../data/memory_key_vault.dart';
import 'pump_app.dart';

void main() {
  setUpAll(loadFonts);
  final asked = DateTime.utc(2027, 4, 12, 4);

  final pages = <String, Widget>{
    'the choice': const ChangeWayPage(now: CloudOpens.pin),
    'a new PIN': const ChooseBackupPin(),
    'the digits': BackupPinPage(
      digits: 6,
      email: 'somebody.with.a.long.name@example.com',
      onEntered: (_) async => const ShutPin(Duration(hours: 23)),
      onForgot: () {},
      onAnother: () {},
      onSignIn: () {},
      hasAsked: true,
    ),
    for (final state in PinResetState.values)
      'forgotten, ${state.name}': ForgottenPinPage(
        reset: PinReset(state, asked, asked),
      ),
  };

  for (final language in spokenLanguages) {
    testWidgets('no word is cut on a small phone in $language', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(320, 640);
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      for (final scale in [1.0, 2.0]) {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        for (final MapEntry(key: name, value: page) in pages.entries) {
          await tester.pumpWidget(
            ProviderScope(
              key: ValueKey((name, scale)),
              overrides: [
                todayProvider.overrideWith(FixedToday.new),
                keyVaultProvider.overrideWithValue(MemoryKeyVault()),
                cloudConfigProvider.overrideWithValue(
                  const CloudConfig(
                    projectId: 'demo',
                    apiKey: 'key',
                    webClientId: 'web',
                  ),
                ),
              ],
              child: MaterialApp(
                theme: themeFor(Palette.day, script: Script.of(language)),
                locale: appLocale(chosen: language, country: 'IN'),
                localizationsDelegates: Texts.localizationsDelegates,
                supportedLocales: [
                  appLocale(chosen: language, country: 'IN'),
                ],
                home: page,
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$name at $scale');
          expect(
            [
              for (final text in tester.renderObjectList<RenderParagraph>(
                find.byType(RichText),
              ))
                if (text.didExceedMaxLines ||
                    text.getMinIntrinsicWidth(double.infinity) >
                        text.size.width + 0.5)
                  text.text.toPlainText(),
            ],
            isEmpty,
            reason: '$name at $scale',
          );
        }
      }
    });
  }
}
