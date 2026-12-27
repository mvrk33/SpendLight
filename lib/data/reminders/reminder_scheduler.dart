import 'dart:convert';

import 'package:flutter/services.dart';

/// One notification, ready to be shown while the app is locked.
final class ReminderNote {
  const ReminderNote({
    required this.id,
    required this.day,
    required this.until,
    required this.title,
    required this.text,
    required this.open,
  });

  final int id;

  /// Dates as `YYYY-MM-DD`.
  final String day;
  final String until;
  final String title;
  final String text;

  /// The page and month to open, such as `bills/2027-02`.
  final String open;
}

/// [allowed] is false when the phone blocks notifications of this app.
/// [stopped] means that it does not let the app work in the background.
typedef ReminderStatus = ({bool allowed, bool stopped});

/// Hands reminders to the phone. What it gets is kept outside the encrypted
/// database, because the phone has to show it while the app is locked.
abstract interface class ReminderScheduler {
  Future<ReminderStatus> status();

  /// Asks the user to allow notifications. The phone may refuse to ask again.
  Future<void> ask();

  /// Replaces everything that was planned.
  Future<void> replace(
    List<ReminderNote> notes, {
    required int minuteOfDay,
    required String channel,
    required String hidden,
  });

  /// Takes back everything, also what is on the screen.
  Future<void> clear();

  /// Sends one in about a minute, the same way as a real one.
  Future<void> test({
    required String title,
    required String text,
    required String channel,
  });

  /// Opens the phone's settings for notifications, or for the whole app.
  Future<void> openSettings({bool ofApp = false});

  /// What a tapped reminder wants to open. Only told once.
  Future<String?> takeTap();

  /// Called when a reminder is tapped while the app is running.
  set onTap(void Function()? callback);
}

class PlatformReminderScheduler implements ReminderScheduler {
  PlatformReminderScheduler() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'tapped') _onTap?.call();
    });
  }

  static const _channel = MethodChannel('spendlight/reminders');

  void Function()? _onTap;

  @override
  set onTap(void Function()? callback) => _onTap = callback;

  @override
  Future<ReminderStatus> status() async {
    final reply = await _channel.invokeMapMethod<String, bool>('status');
    return (
      allowed: reply?['allowed'] ?? false,
      stopped: reply?['stopped'] ?? false,
    );
  }

  @override
  Future<void> ask() => _channel.invokeMethod('ask');

  @override
  Future<void> replace(
    List<ReminderNote> notes, {
    required int minuteOfDay,
    required String channel,
    required String hidden,
  }) => _channel.invokeMethod(
    'replace',
    jsonEncode({
      'channel': channel,
      'hidden': hidden,
      'items': [
        for (final note in notes)
          {
            'id': note.id,
            'day': note.day,
            'minute': minuteOfDay,
            'until': note.until,
            'title': note.title,
            'text': note.text,
            'open': note.open,
          },
      ],
    }),
  );

  @override
  Future<void> clear() => _channel.invokeMethod('clear');

  @override
  Future<void> test({
    required String title,
    required String text,
    required String channel,
  }) => _channel.invokeMethod('test', {
    'title': title,
    'text': text,
    'channel': channel,
  });

  @override
  Future<void> openSettings({bool ofApp = false}) =>
      _channel.invokeMethod('openSettings', ofApp);

  @override
  Future<String?> takeTap() => _channel.invokeMethod<String>('takeTap');
}
