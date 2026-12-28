import '../domain/models.dart';
import '../l10n/app_localizations.dart';

/// What happened between the user and somebody, as the button for it says.
String debtName(Texts texts, DebtMoveKind kind) => switch (kind) {
  DebtMoveKind.lent => texts.debtLent,
  DebtMoveKind.gotBack => texts.debtGotBack,
  DebtMoveKind.borrowed => texts.debtBorrowed,
  DebtMoveKind.paidBack => texts.debtPaidBack,
};

/// Money that came to the user, so that it can be told apart from what left.
bool isIncoming(DebtMoveKind kind) =>
    kind == DebtMoveKind.gotBack || kind == DebtMoveKind.borrowed;
