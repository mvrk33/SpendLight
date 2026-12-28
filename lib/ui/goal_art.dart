import '../domain/indian_letters.dart';
import '../domain/models.dart';
import '../domain/note_key.dart';
import 'icons.dart';

/// What a goal is about, for its icon.
enum GoalArt {
  trip(AppIcon.plane),
  gift(AppIcon.gift),
  rain(AppIcon.umbrella),
  phone(AppIcon.phone),
  home(AppIcon.home),
  yearly(AppIcon.repeat),
  general(AppIcon.flag);

  const GoalArt(this.icon);

  final AppIcon icon;
}

const _artWords = {
  'trip': GoalArt.trip,
  'holiday': GoalArt.trip,
  'holidays': GoalArt.trip,
  'vacation': GoalArt.trip,
  'travel': GoalArt.trip,
  'beach': GoalArt.trip,
  'goa': GoalArt.trip,
  'gift': GoalArt.gift,
  'gifts': GoalArt.gift,
  'present': GoalArt.gift,
  'birthday': GoalArt.gift,
  'phone': GoalArt.phone,
  'smartphone': GoalArt.phone,
  'iphone': GoalArt.phone,
  'mobile': GoalArt.phone,
  'tablet': GoalArt.phone,
  'ipad': GoalArt.phone,
  'home': GoalArt.home,
  'house': GoalArt.home,
  'flat': GoalArt.home,
  'apartment': GoalArt.home,
  'furniture': GoalArt.home,
  'sofa': GoalArt.home,
  'kitchen': GoalArt.home,
  'यात्रा': GoalArt.trip,
  'yatra': GoalArt.trip,
  'ट्रिप': GoalArt.trip,
  'घूमने': GoalArt.trip,
  'ghumne': GoalArt.trip,
  'छुट्टी': GoalArt.trip,
  'छुट्टियां': GoalArt.trip,
  'गोवा': GoalArt.trip,
  'तोहफा': GoalArt.gift,
  'tohfa': GoalArt.gift,
  'उपहार': GoalArt.gift,
  'गिफ्ट': GoalArt.gift,
  'जन्मदिन': GoalArt.gift,
  'janamdin': GoalArt.gift,
  'janmdin': GoalArt.gift,
  'फोन': GoalArt.phone,
  'मोबाइल': GoalArt.phone,
  'स्मार्टफोन': GoalArt.phone,
  'घर': GoalArt.home,
  'ghar': GoalArt.home,
  'मकान': GoalArt.home,
  'फ्लैट': GoalArt.home,
  'सोफा': GoalArt.home,
  'फर्नीचर': GoalArt.home,
  'रसोई': GoalArt.home,
  'इमरजेंसी': GoalArt.rain,
  'आपातकाल': GoalArt.rain,
  'मुश्किल': GoalArt.rain,
  'rainy': GoalArt.rain,
  'emergency': GoalArt.rain,
};

/// What a goal is about. Its type decides where it says enough. A need or a
/// want can be anything, so there a clear word in its [name] helps.
GoalArt goalArt(GoalType type, String name) => switch (type) {
  GoalType.trip => GoalArt.trip,
  GoalType.gift => GoalArt.gift,
  GoalType.emergency => GoalArt.rain,
  GoalType.yearly => GoalArt.yearly,
  GoalType.need || GoalType.want =>
    plainLetters(noteKey(name))
            .split(' ')
            .map((word) => _artWords[word])
            .nonNulls
            .firstOrNull ??
        GoalArt.general,
};
