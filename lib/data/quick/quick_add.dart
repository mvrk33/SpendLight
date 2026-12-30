import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/quick_entry.dart';

/// One that waited. Without an [entry] it can never be read again, which Android's
/// side only says after a second start of the app.
typedef Waiting = ({String id, FromHome? entry});

/// Adding on the home screen, and the encrypted inbox where new expenses wait
/// until the database is open.
abstract interface class QuickAdd {
  /// Lets the widget add by itself, with what its small sheet has to know.
  Future<void> allow(QuickSettings settings);

  /// Everything goes through the app again. What waits stays.
  Future<void> forbid();

  /// Also throws away what waits.
  Future<void> erase();

  /// What waits, the oldest first. It comes again until it is [done].
  Future<List<Waiting>> take();

  /// Only once they are saved. [known] are those that were there before, which the
  /// notification then says.
  Future<void> done(List<String> ids, {bool known = false});

  /// IDs of those that were undone on the widget after the app had taken them.
  /// They come again until [forgetUndone].
  Future<List<String>> undone();

  Future<void> forgetUndone(List<String> ids);

  /// The usual one that was tapped where the PIN comes first. Only told once.
  Future<QuickEntry?> takeHeld();

  /// [onUndone] is called when that happens while the app is running.
  void listen(void Function() onUndone);
}

class PlatformQuickAdd implements QuickAdd {
  const PlatformQuickAdd();

  static const _channel = MethodChannel('spendlight/quick');

  static FromHome? _read(String? json) {
    if (json == null) return null;
    try {
      return FromHome.fromJson(jsonDecode(json));
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> allow(QuickSettings settings) =>
      _channel.invokeMethod('allow', jsonEncode(settings.toJson()));

  @override
  Future<void> forbid() => _channel.invokeMethod('forbid');

  @override
  Future<void> erase() => _channel.invokeMethod('erase');

  @override
  Future<List<Waiting>> take() async {
    final found = await _channel.invokeMapMethod<String, String?>('take');
    return [
      for (final MapEntry(key: id, value: json) in (found ?? const {}).entries)
        (id: id, entry: _read(json)),
    ];
  }

  @override
  Future<void> done(List<String> ids, {bool known = false}) =>
      _channel.invokeMethod(known ? 'known' : 'done', ids);

  @override
  Future<List<String>> undone() async =>
      await _channel.invokeListMethod<String>('undone') ?? const [];

  @override
  Future<void> forgetUndone(List<String> ids) =>
      _channel.invokeMethod('forgetUndone', ids);

  @override
  void listen(void Function() onUndone) =>
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'undone') onUndone();
      });

  @override
  Future<QuickEntry?> takeHeld() async =>
      switch (_read(await _channel.invokeMethod<String>('takeHeld'))) {
        final QuickEntry entry => entry,
        _ => null,
      };
}

/// What the small sheet over the home screen can do. It runs apart from the app.
abstract interface class QuickSheetHost {
  /// Null when it may not add anything.
  Future<QuickSettings?> settings();

  /// The built-in category that was tapped on the widget "Quick add", or null.
  Future<String?> category();

  /// Puts it into the inbox. [said] is for the widget. False when that is not
  /// allowed any more.
  Future<bool> add(QuickEntry entry, {required String said});

  Future<void> close();
}

class PlatformQuickSheetHost implements QuickSheetHost {
  const PlatformQuickSheetHost();

  static const _channel = MethodChannel('spendlight/quick_sheet');

  @override
  Future<QuickSettings?> settings() async {
    final json = await _channel.invokeMethod<String>('settings');
    return json == null ? null : QuickSettings.fromJson(jsonDecode(json));
  }

  @override
  Future<String?> category() => _channel.invokeMethod<String>('category');

  @override
  Future<bool> add(QuickEntry entry, {required String said}) async =>
      await _channel.invokeMethod<bool>('add', {
        'entry': jsonEncode(entry.toJson()),
        'said': said,
      }) ??
      false;

  @override
  Future<void> close() => _channel.invokeMethod('close');
}
