// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class TextsEn extends Texts {
  TextsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Spendlight';

  @override
  String get tabMonth => 'Month';

  @override
  String get tabPlan => 'Plan';

  @override
  String get tabInsights => 'Insights';

  @override
  String get settings => 'Settings';

  @override
  String get monthEmptyTitle => 'Your month starts here';

  @override
  String get monthEmptyBody =>
      'Set your salary and fixed expenses to see what is left to spend.';

  @override
  String get planEmptyTitle => 'Plan what comes next';

  @override
  String get planEmptyBody =>
      'Trips, gifts, needs and wants will be ranked here, most important first.';

  @override
  String get insightsEmptyTitle => 'Nothing to compare yet';

  @override
  String get insightsEmptyBody =>
      'Once you have logged some spending, this shows where it went.';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'Same as phone';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeBlack => 'True black';

  @override
  String get privacyNote =>
      'Your data is encrypted on this phone. Spendlight has no ads and no tracking.';

  @override
  String get recoveryTitle => 'Your data could not be opened';

  @override
  String get recoverySafe =>
      'It is still on this phone and nothing has been changed.';

  @override
  String get recoveryKeyUnavailable =>
      'The phone did not release the key that protects it. This can be temporary. Try again, or restart the phone first.';

  @override
  String get recoveryKeyMissing =>
      'The key that protects it is missing from this phone.';

  @override
  String get recoveryDamaged => 'The file may be damaged.';

  @override
  String get recoveryNewer =>
      'It was saved by a newer version of Spendlight. Update the app to open it.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get startFresh => 'Start fresh';

  @override
  String get startFreshTitle => 'Start with an empty app?';

  @override
  String get startFreshBody =>
      'Your old data stays on this phone in case it can be opened later, but the app will not show it.';

  @override
  String get cancel => 'Cancel';
}
