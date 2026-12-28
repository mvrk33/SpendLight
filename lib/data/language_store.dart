import 'package:flutter/services.dart';

/// The language that was chosen for this app, or null for that of the phone.
///
/// The phone keeps it, outside the database, because the lock screen has to
/// speak it too. Where Android or iOS has a setting for the language of each
/// app, it is that very setting, so the two can never disagree. It says nothing
/// about anybody's money.
abstract interface class LanguageStore {
  Future<String?> read();

  Future<void> write(String? language);
}

class PlatformLanguageStore implements LanguageStore {
  const PlatformLanguageStore();

  static const _channel = MethodChannel('spendlight/device');

  @override
  Future<String?> read() => _channel.invokeMethod<String>('language');

  @override
  Future<void> write(String? language) =>
      _channel.invokeMethod<void>('setLanguage', language);
}
