import 'dart:convert';

import 'package:flutter/services.dart';

/// Event Counter, an app for dates on the same phone. It asks Spendlight, and
/// never the other way round. What it may see is kept outside the encrypted
/// database, because it can ask while Spendlight is locked or closed.
abstract interface class EventCounter {
  /// Whether it is on this phone, and really is that app.
  Future<bool> isInstalled();

  /// Replaces everything it may see.
  Future<void> share(Map<String, Object?> file);

  /// Takes everything back. It then sees nothing.
  Future<void> clear();

  /// What it wants to be opened. Only told once.
  Future<Map<String, String>?> takeWish();

  /// [onAsked] is called when there is a wish while the app is running.
  void listen(void Function() onAsked);
}

class PlatformEventCounter implements EventCounter {
  const PlatformEventCounter();

  static const _channel = MethodChannel('spendlight/link');

  @override
  void listen(void Function() onAsked) => _channel.setMethodCallHandler(
    (call) async => call.method == 'asked' ? onAsked() : null,
  );

  @override
  Future<bool> isInstalled() async =>
      await _channel.invokeMethod<bool>('isInstalled') ?? false;

  @override
  Future<void> share(Map<String, Object?> file) =>
      _channel.invokeMethod('share', jsonEncode(file));

  @override
  Future<void> clear() => _channel.invokeMethod('clear');

  @override
  Future<Map<String, String>?> takeWish() =>
      _channel.invokeMapMethod<String, String>('takeWish');
}
