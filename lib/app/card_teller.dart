import 'package:flutter/widgets.dart';

import '../data/home_widget/home_widget.dart';
import '../domain/widget_cards.dart';
import '../l10n/app_localizations.dart';
import '../state/widget_cards.dart';
import '../ui/money_format.dart';

/// Tells the phone what the smaller widgets on the home screen may say. Part of
/// `HomeWidgetKeeper`, which knows when anything can have changed.
class CardTeller {
  CardTeller(this._phone);

  final HomeWidget? _phone;

  /// What it was told last, to leave it alone when nothing changed.
  String? _told;
  String? _spoken;

  bool get hasTold => _told != null;

  /// The phone has thrown away what it was told.
  void forget() => _told = null;

  Future<void> tell(
    BuildContext context,
    CardPlan plan,
    MoneyFormat format,
  ) async {
    final phone = _phone;
    if (phone == null) return;
    final all = switch (plan.facts) {
      null => '',
      final facts => cardsFile(context, facts, format),
    };
    if (all == _told) return;
    _told = all;
    try {
      await (all.isEmpty ? phone.clearCards() : phone.replaceCards(all));
    } on Object {
      // Something newer may have been told since.
      if (_told != all) return;
      // Tried again with the next change, or when the app starts.
      _told = null;
      if (all.isEmpty) return;
      // Until then the home screen would go on showing the old amounts.
      try {
        await phone.clearCards();
      } on Object {
        // Nothing more can be done from here.
      }
    }
  }

  /// Also while the app is locked: they say nothing about anybody's money.
  Future<void> speak(Texts texts) async {
    if (texts.localeName == _spoken) return;
    _spoken = texts.localeName;
    try {
      await _phone?.speakCards(cardWords(texts));
    } on Object {
      // Tried again when the app starts. Until then they stay as they are.
    }
  }
}

/// The page that a tap on one of them opens. Null for the first page of the app.
///
/// [about] comes from what the app itself has told the phone. A page for
/// something that is gone says so.
String? pathOfCard(AskedCard card) {
  final (:kind, :about) = card;
  final id = about == null ? null : Uri.encodeComponent(about);
  return switch (kind) {
    WidgetKind.today => null,
    WidgetKind.slim => id == null ? null : '/activity',
    WidgetKind.bill => '/bills',
    WidgetKind.quickAdd =>
      id == null ? '/entry/new' : '/entry/new?category=$id',
    WidgetKind.goals => id == null ? '/plan' : '/goals/item/$id',
    WidgetKind.occasion || WidgetKind.festivals =>
      // Android asks which one a new widget is for.
      about != null && about.startsWith(chooseFor)
          ? '/settings/widget/occasion?for=${about.substring(chooseFor.length)}'
          : id == null
          ? '/plan'
          : '/occasions/item/$id',
    WidgetKind.week || WidgetKind.whereItWent => '/insights',
    WidgetKind.split => id == null ? '/people' : '/people/$id',
    WidgetKind.loan => id == null ? '/bills' : '/loans/item/$id',
  };
}

/// Stands before the number of the widget that an occasion is chosen for.
const chooseFor = 'choose:';
