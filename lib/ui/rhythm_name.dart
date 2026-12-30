import '../domain/bill_rhythm.dart';
import '../domain/models.dart';
import '../l10n/app_localizations.dart';

/// "Every month", "Every 2 weeks" or "Every year".
String rhythmName(Texts texts, BillRepeat repeat, int every) =>
    switch (repeat) {
      BillRepeat.week => texts.repeatWeeks(every),
      BillRepeat.month when every == 12 => texts.repeatYear,
      BillRepeat.month => texts.repeatMonths(every),
    };

extension RhythmName on BillRhythm {
  String nameIn(Texts texts) =>
      isOnce ? texts.billOnce : rhythmName(texts, repeat, every);
}
