import 'dart:convert';

import 'package:flutter/services.dart';

/// What the live notification says, in words that are ready to be shown while the
/// app is locked.
final class LiveNote {
  const LiveNote({
    required this.id,
    required this.until,
    required this.title,
    required this.text,
    required this.short,
    required this.done,
    required this.isOnLockScreen,
    required this.channel,
    required this.add,
    required this.end,
    this.waiting = '',
  });

  /// Which start it belongs to.
  final int id;

  /// The last day, as `YYYY-MM-DD`.
  final String until;
  final String title;
  final String text;

  /// For the small capsule at the top of the screen. Empty without an amount.
  final String short;

  /// How much of the bar is full, out of 1000. Null without one.
  final int? done;
  final bool isOnLockScreen;

  /// The name in the phone's settings, and the words on both buttons.
  final String channel;
  final String add;
  final String end;

  /// In place of [text] while something from the widget waits to be counted.
  /// Empty where that never counts.
  final String waiting;

  String toJson() => jsonEncode({
    'id': id,
    'until': until,
    'title': title,
    'text': text,
    'short': short,
    'done': done,
    'lock': isOnLockScreen,
    'channel': channel,
    'add': add,
    'end': end,
    'waiting': waiting,
  });
}

/// The notification that keeps in view what is being spent right now. What it
/// gets is kept outside the encrypted database, because the phone has to end it
/// in time while the app is closed.
abstract interface class LiveSpending {
  /// In place of the one before. False when the phone does not show it.
  Future<bool> start(LiveNote note);

  /// Says something else. False when it has ended meanwhile, such as with a swipe,
  /// and then nothing is shown again.
  Future<bool> update(LiveNote note);

  Future<void> end();

  /// [onEnded] is called when it may have ended outside of the app.
  void listen(void Function() onEnded);
}

class PlatformLiveSpending implements LiveSpending {
  const PlatformLiveSpending();

  static const _channel = MethodChannel('spendlight/live');

  @override
  void listen(void Function() onEnded) =>
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'ended') onEnded();
      });

  @override
  Future<bool> start(LiveNote note) async =>
      await _channel.invokeMethod<bool>('start', note.toJson()) ?? false;

  @override
  Future<bool> update(LiveNote note) async =>
      await _channel.invokeMethod<bool>('update', note.toJson()) ?? false;

  @override
  Future<void> end() => _channel.invokeMethod('end');
}
