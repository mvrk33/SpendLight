import 'dart:convert';

import 'package:flutter/services.dart';

/// What the widget shows on one day, in words that are ready to be shown while
/// the app is locked.
final class HomeWidgetNote {
  const HomeWidgetNote({
    required this.day,
    required this.label,
    required this.amount,
    required this.line,
    required this.lit,
    required this.isOver,
  });

  /// The date as `YYYY-MM-DD`.
  final String day;
  final String label;
  final String amount;

  /// The line below the amount. Only shown where the widget has room for it.
  final String line;

  /// How much of the bar is yellow, out of 1000.
  final int lit;

  /// The month is over its plan, by that amount.
  final bool isOver;
}

/// [isUsed] says whether the widget is on the home screen, and [canAdd] whether
/// the phone lets the app offer to put it there.
typedef HomeWidgetStatus = ({bool isUsed, bool canAdd});

/// What was asked for from outside the app: an expense, one for what the live
/// notification keeps in view, or only the page of that.
enum AskedPage { add, addLive, openLive }

/// The widget on the home screen, and the other ways to add an expense from
/// outside the app. What the widget gets is kept outside the encrypted database,
/// because the phone has to show it while the app is locked.
abstract interface class HomeWidget {
  Future<HomeWidgetStatus> status();

  /// Replaces everything the widget may say. [later] is for when none of the
  /// [notes] is about the day it is.
  Future<void> replace(List<HomeWidgetNote> notes, {required String later});

  /// Takes everything back. The widget then shows no amounts.
  Future<void> clear();

  /// Hands over the words that Android shows by itself, which are English
  /// otherwise: [add] on the plus, in the menu of the icon and in the quick
  /// settings, and [hidden] in place of amounts.
  Future<void> speak({required String add, required String hidden});

  /// Asks the phone to put the widget on the home screen. The user decides.
  Future<void> add();

  /// What was asked for from outside the app. Only told once.
  Future<AskedPage?> takeAsked();

  /// [onAsked] is called when that happens while the app is running, and
  /// [onChanged] when the first widget was added or the last one removed.
  void listen({
    required void Function() onAsked,
    required void Function() onChanged,
  });
}

class PlatformHomeWidget implements HomeWidget {
  const PlatformHomeWidget();

  static const _channel = MethodChannel('spendlight/home');

  @override
  void listen({
    required void Function() onAsked,
    required void Function() onChanged,
  }) => _channel.setMethodCallHandler(
    (call) async => switch (call.method) {
      'asked' => onAsked(),
      'changed' => onChanged(),
      _ => null,
    },
  );

  @override
  Future<HomeWidgetStatus> status() async {
    final reply = await _channel.invokeMapMethod<String, bool>('status');
    return (
      isUsed: reply?['isUsed'] ?? false,
      canAdd: reply?['canAdd'] ?? false,
    );
  }

  @override
  Future<void> replace(List<HomeWidgetNote> notes, {required String later}) =>
      _channel.invokeMethod(
        'replace',
        jsonEncode({
          'later': later,
          'days': [
            for (final note in notes)
              {
                'day': note.day,
                'label': note.label,
                'amount': note.amount,
                'line': note.line,
                'lit': note.lit,
                'over': note.isOver,
              },
          ],
        }),
      );

  @override
  Future<void> clear() => _channel.invokeMethod('clear');

  @override
  Future<void> speak({required String add, required String hidden}) =>
      _channel.invokeMethod('speak', {'add': add, 'hidden': hidden});

  @override
  Future<void> add() => _channel.invokeMethod('add');

  @override
  Future<AskedPage?> takeAsked() async => AskedPage.values
      .asNameMap()[await _channel.invokeMethod<String>('takeAsked')];
}
