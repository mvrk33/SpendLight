import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/quick_entry.dart';

/// One that waited. Without an [entry] it can never be read again.
typedef Waiting = ({String id, QuickEntry? entry});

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

  /// Only once they are saved.
  Future<void> done(List<String> ids);

  /// The usual one that was tapped where the PIN comes first. Only told once.
  Future<QuickEntry?> takeHeld();
}

class PlatformQuickAdd implements QuickAdd {
  const PlatformQuickAdd();

  static const _channel = MethodChannel('spendlight/quick');

  static QuickEntry? _read(String? json) {
    if (json == null) return null;
    try {
      return QuickEntry.fromJson(jsonDecode(json));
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
  Future<void> done(List<String> ids) => _channel.invokeMethod('done', ids);

  @override
  Future<QuickEntry?> takeHeld() async =>
      _read(await _channel.invokeMethod<String>('takeHeld'));
}

/// What the small sheet over the home screen can do. It runs apart from the app.
abstract interface class QuickSheetHost {
  /// Null when it may not add anything.
  Future<QuickSettings?> settings();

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
  Future<bool> add(QuickEntry entry, {required String said}) async =>
      await _channel.invokeMethod<bool>('add', {
        'entry': jsonEncode(entry.toJson()),
        'said': said,
      }) ??
      false;

  @override
  Future<void> close() => _channel.invokeMethod('close');
}
