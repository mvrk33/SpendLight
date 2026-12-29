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

/// Something that the widget adds with one tap.
final class HomeWidgetUsual {
  const HomeWidgetUsual({
    required this.key,
    required this.label,
    required this.text,
    required this.note,
    required this.amount,
    required this.categoryId,
    required this.icon,
  });

  final String key;

  /// What stands on it: a name, and the amount in words.
  final String label;
  final String text;

  /// What becomes of the expense.
  final String note;
  final int amount;
  final String categoryId;

  /// The name of its picture in `assets/icons3d`.
  final String icon;

  Map<String, Object?> toJson() => {
    'key': key,
    'label': label,
    'text': text,
    'note': note,
    'amount': amount,
    'category': categoryId,
    'icon': icon,
  };
}

/// [isUsed] says whether the widget is on the home screen, and [canAdd] whether
/// the phone lets the app offer to put it there.
typedef HomeWidgetStatus = ({bool isUsed, bool canAdd});

/// What was asked for from outside the app: an expense, one for what the live
/// notification keeps in view, only the page of that, or a usual one that was
/// tapped on the widget and waited for the PIN.
enum AskedPage { add, addLive, openLive, addUsual }

/// The widget on the home screen, and the other ways to add an expense from
/// outside the app. What the widget gets is kept outside the encrypted database,
/// because the phone has to show it while the app is locked.
abstract interface class HomeWidget {
  Future<HomeWidgetStatus> status();

  /// Replaces everything the widget may say. [later] is for when none of the
  /// [notes] is about the day it is. [usual] can be added with one tap.
  Future<void> replace(
    List<HomeWidgetNote> notes, {
    required String later,
    List<HomeWidgetUsual> usual = const [],
  });

  /// Takes everything back. The widget then shows no amounts.
  Future<void> clear();

  /// Hands over the words that Android shows by itself, which are English
  /// otherwise: [add] on the plus, in the menu of the icon and in the quick
  /// settings, and [hidden] in place of amounts. After something was added there
  /// it says [added], or [addedWhat] with its name in place of `{}`, and [undo].
  /// Until the app has counted it, [waiting] stands above what is left.
  Future<void> speak({
    required String add,
    required String hidden,
    required String undo,
    required String added,
    required String addedWhat,
    required String waiting,
  });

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
  Future<void> replace(
    List<HomeWidgetNote> notes, {
    required String later,
    List<HomeWidgetUsual> usual = const [],
  }) => _channel.invokeMethod(
    'replace',
    jsonEncode({
      'later': later,
      'usual': [for (final one in usual) one.toJson()],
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
  Future<void> speak({
    required String add,
    required String hidden,
    required String undo,
    required String added,
    required String addedWhat,
    required String waiting,
  }) => _channel.invokeMethod('speak', {
    'add': add,
    'hidden': hidden,
    'undo': undo,
    'added': added,
    'addedWhat': addedWhat,
    'waiting': waiting,
  });

  @override
  Future<void> add() => _channel.invokeMethod('add');

  @override
  Future<AskedPage?> takeAsked() async => AskedPage.values
      .asNameMap()[await _channel.invokeMethod<String>('takeAsked')];
}
