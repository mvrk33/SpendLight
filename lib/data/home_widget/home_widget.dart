import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/widget_cards.dart';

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
/// [kinds] are the smaller widgets that are there as well, and [occasions] says
/// which occasion each widget for one shows, by the number that Android gave it.
/// An empty text is for whichever comes next.
typedef HomeWidgetStatus = ({
  bool isUsed,
  bool canAdd,
  Set<WidgetKind> kinds,
  Map<int, String> occasions,
});

/// What was asked for from outside the app: an expense, one for what the live
/// notification keeps in view, only the page of that, or a usual one that was
/// tapped on the widget and waited for the PIN. [openCard] is for the page of a
/// smaller widget, see [HomeWidget.takeCard].
enum AskedPage { add, addLive, openLive, addUsual, openCard }

/// Which of the smaller widgets was tapped, and the ID of what it is about.
typedef AskedCard = ({WidgetKind kind, String? about});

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
  /// settings, [hidden] in place of amounts, and [open] on a new widget that was
  /// told nothing yet. After something was added there
  /// it says [added], or [addedWhat] with its name in place of `{}`, and [undo].
  /// Until the app has counted it, [waiting] stands above what is left.
  Future<void> speak({
    required String add,
    required String hidden,
    required String open,
    required String undo,
    required String added,
    required String addedWhat,
    required String waiting,
  });

  /// Asks the phone to put the widget on the home screen. The user decides.
  Future<void> add();

  /// What was asked for from outside the app. Only told once.
  Future<AskedPage?> takeAsked();

  /// Goes with [AskedPage.openCard], after it was taken.
  Future<AskedCard?> takeCard();

  /// Replaces everything that the smaller widgets may say. [cards] is the text of
  /// the file that is kept for them.
  Future<void> replaceCards(String cards);

  /// Takes that back. They then show dots.
  Future<void> clearCards();

  /// Hands over the words that they need without any of that, by their names on
  /// Android's side.
  Future<void> speakCards(Map<String, String> words);

  /// Asks the phone to put one of them on the home screen. The user decides.
  /// [occasion] is for [WidgetKind.occasion]. Without it the next one shows.
  Future<void> addCard(WidgetKind kind, {String? occasion});

  /// Another occasion for the widget with that number. Null for the next one.
  Future<void> chooseOccasion(int widget, String? occasion);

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
    final reply = await _channel.invokeMapMethod<String, Object?>('status');
    final kinds = WidgetKind.values.asNameMap();
    return (
      isUsed: reply?['isUsed'] == true,
      canAdd: reply?['canAdd'] == true,
      kinds: {
        if (reply?['kinds'] case final List<Object?> names)
          for (final name in names) ?kinds[name],
      },
      occasions: {
        if (reply?['occasions'] case final Map<Object?, Object?> chosen)
          for (final MapEntry(:key, :value) in chosen.entries)
            if (key is int && value is String) key: value,
      },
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
    required String open,
    required String undo,
    required String added,
    required String addedWhat,
    required String waiting,
  }) => _channel.invokeMethod('speak', {
    'add': add,
    'hidden': hidden,
    'open': open,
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

  @override
  Future<AskedCard?> takeCard() async {
    final card = await _channel.invokeMapMethod<String, String?>('takeCard');
    final kind = WidgetKind.values.asNameMap()[card?['kind']];
    return kind == null ? null : (kind: kind, about: card?['about']);
  }

  @override
  Future<void> replaceCards(String cards) =>
      _channel.invokeMethod('replaceCards', cards);

  @override
  Future<void> clearCards() => _channel.invokeMethod('clearCards');

  @override
  Future<void> speakCards(Map<String, String> words) =>
      _channel.invokeMethod('speak', words);

  @override
  Future<void> addCard(WidgetKind kind, {String? occasion}) => _channel
      .invokeMethod('addCard', {'kind': kind.name, 'occasion': occasion});

  @override
  Future<void> chooseOccasion(int widget, String? occasion) => _channel
      .invokeMethod('chooseOccasion', {'widget': widget, 'occasion': occasion});
}
