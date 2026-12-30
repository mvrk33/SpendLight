import 'package:material_ui/material_ui.dart';

import '../domain/calendar.dart';
import '../domain/festivals.dart';
import '../l10n/app_localizations.dart';
import 'dates.dart';
import 'icons.dart';
import 'palette.dart';

/// The usual name of a festival in the language of [texts]. Null for one that a
/// newer list has and this version cannot name.
String? festivalName(Texts texts, String key) => switch (key) {
  'ugadi' => texts.festivalUgadi,
  'gudi-padwa' => texts.festivalGudiPadwa,
  'rama-navami' => texts.festivalRamaNavami,
  'mahavir-jayanti' => texts.festivalMahavirJayanti,
  'akshaya-tritiya' => texts.festivalAkshayaTritiya,
  'buddha-purnima' => texts.festivalBuddhaPurnima,
  'rath-yatra' => texts.festivalRathYatra,
  'bonalu' => texts.festivalBonalu,
  'varalakshmi-vratam' => texts.festivalVaralakshmiVratam,
  'raksha-bandhan' => texts.festivalRakshaBandhan,
  'janmashtami' => texts.festivalJanmashtami,
  'hartalika-teej' => texts.festivalHartalikaTeej,
  'ganesh-chaturthi' => texts.festivalGaneshChaturthi,
  'bathukamma' => texts.festivalBathukamma,
  'navratri' => texts.festivalNavratri,
  'durga-puja' => texts.festivalDurgaPuja,
  'dasara' => texts.festivalDasara,
  'karwa-chauth' => texts.festivalKarwaChauth,
  'diwali' => texts.festivalDiwali,
  'bhai-dooj' => texts.festivalBhaiDooj,
  'chhath-puja' => texts.festivalChhathPuja,
  'guru-nanak-jayanti' => texts.festivalGuruNanakJayanti,
  'guru-gobind-singh-jayanti' => texts.festivalGuruGobindSinghJayanti,
  'vasant-panchami' => texts.festivalVasantPanchami,
  'maha-shivaratri' => texts.festivalMahaShivaratri,
  'holi' => texts.festivalHoli,
  'sankranti' => texts.festivalSankranti,
  'pongal' => texts.festivalPongal,
  'tamil-new-year' => texts.festivalTamilNewYear,
  'vishu' => texts.festivalVishu,
  'vaisakhi' => texts.festivalVaisakhi,
  'pohela-boishakh' => texts.festivalPohelaBoishakh,
  'onam' => texts.festivalOnam,
  'ramadan' => texts.festivalRamadan,
  'eid-al-fitr' => texts.festivalEidAlFitr,
  'eid-al-adha' => texts.festivalEidAlAdha,
  'ashura' => texts.festivalAshura,
  'milad' => texts.festivalMilad,
  'good-friday' => texts.festivalGoodFriday,
  'easter' => texts.festivalEaster,
  'lunar-new-year' => texts.festivalLunarNewYear,
  'hanukkah' => texts.festivalHanukkah,
  'parsi-new-year' => texts.festivalParsiNewYear,
  'mothers-day' => texts.festivalMothersDay,
  'fathers-day' => texts.festivalFathersDay,
  'new-year' => texts.festivalNewYear,
  'republic-day' => texts.festivalRepublicDay,
  'valentines-day' => texts.festivalValentinesDay,
  'womens-day' => texts.festivalWomensDay,
  'ambedkar-jayanti' => texts.festivalAmbedkarJayanti,
  'maharashtra-day' => texts.festivalMaharashtraDay,
  'telangana-day' => texts.festivalTelanganaDay,
  'independence-day' => texts.festivalIndependenceDay,
  'teachers-day' => texts.festivalTeachersDay,
  'kannada-rajyotsava' => texts.festivalKannadaRajyotsava,
  'kerala-piravi' => texts.festivalKeralaPiravi,
  'childrens-day' => texts.festivalChildrensDay,
  'christmas' => texts.festivalChristmas,
  'kumbh-haridwar' => texts.festivalKumbhHaridwar,
  'kumbh-nashik' => texts.festivalKumbhNashik,
  'kumbh-prayagraj' => texts.festivalKumbhPrayagraj,
  'kumbh-ujjain' => texts.festivalKumbhUjjain,
  'mahamaham' => texts.festivalMahamaham,
  'mahamastakabhisheka' => texts.festivalMahamastakabhisheka,
  'medaram-jatara' => texts.festivalMedaramJatara,
  'pushkaralu-bhima' => texts.festivalPushkaraluBhima,
  'pushkaralu-ganga' => texts.festivalPushkaraluGanga,
  'pushkaralu-godavari' => texts.festivalPushkaraluGodavari,
  'pushkaralu-kaveri' => texts.festivalPushkaraluKaveri,
  'pushkaralu-krishna' => texts.festivalPushkaraluKrishna,
  'pushkaralu-narmada' => texts.festivalPushkaraluNarmada,
  'pushkaralu-pranahita' => texts.festivalPushkaraluPranahita,
  'pushkaralu-pushkaravahini' => texts.festivalPushkaraluPushkaravahini,
  'pushkaralu-saraswati' => texts.festivalPushkaraluSaraswati,
  'pushkaralu-sindhu' => texts.festivalPushkaraluSindhu,
  'pushkaralu-tungabhadra' => texts.festivalPushkaraluTungabhadra,
  'pushkaralu-yamuna' => texts.festivalPushkaraluYamuna,
  _ => null,
};

String festivalGroupName(Texts texts, FestivalGroup group) => switch (group) {
  FestivalGroup.telugu => texts.festivalsOfTelugu,
  FestivalGroup.tamil => texts.festivalsOfTamil,
  FestivalGroup.kannada => texts.festivalsOfKannada,
  FestivalGroup.malayalam => texts.festivalsOfMalayalam,
  FestivalGroup.marathi => texts.festivalsOfMarathi,
  FestivalGroup.bengali => texts.festivalsOfBengali,
  FestivalGroup.hindi => texts.festivalsOfHindi,
  FestivalGroup.sikh => texts.festivalsOfSikh,
  FestivalGroup.islam => texts.festivalsOfIslam,
  FestivalGroup.christian => texts.festivalsOfChristian,
  FestivalGroup.buddhist => texts.festivalsOfBuddhist,
  FestivalGroup.jain => texts.festivalsOfJain,
  FestivalGroup.india => texts.festivalsOfIndia,
  FestivalGroup.world => texts.festivalsOfWorld,
};

/// When it is, in as many words as are true: a day with its weekday, "around"
/// or "expected" where nobody has announced it, or only a month or a year. With
/// [planned] it stands for those days of the user, which begin with the festival.
String festivalDay(
  BuildContext context,
  Festival festival,
  FestivalDate date, {
  ({Day start, Day? end})? planned,
}) {
  final texts = Texts.of(context);
  final Day(:year, :month) = date.start;
  final (:start, :end) = planned ?? (start: date.start, end: date.end);
  final days = daysOf(context, start, end);
  // Whoever chose several days knows more than the list.
  if (!date.hasDay && planned != null && end != null && end > start) {
    return days;
  }
  return switch (date.certainty) {
    DateCertainty.official => days,
    DateCertainty.expected when festival.isByMoon => texts.festivalAround(days),
    DateCertainty.expected => texts.festivalExpected(days),
    DateCertainty.month => texts.festivalExpected(
      monthOfYear(context, year, month),
    ),
    DateCertainty.year => texts.festivalExpected(yearName(context, year)),
  };
}

/// A picture of a festival, from Fluent Emoji like all others.
class FestivalPicture extends StatelessWidget {
  const FestivalPicture(this.festival, {this.size = 30, super.key});

  final Festival festival;
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/festivals/${festival.picture}.webp',
    width: size,
    height: size,
    excludeFromSemantics: true,
    filterQuality: FilterQuality.medium,
  );
}

/// The same on a soft tile, for the start of a row.
class FestivalTile extends StatelessWidget {
  const FestivalTile(this.festival, {super.key});

  final Festival festival;

  @override
  Widget build(BuildContext context) => Container(
    width: IconTile.usual,
    height: IconTile.usual,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: Palette.of(context).field,
      borderRadius: BorderRadius.circular(IconTile.usual * 0.33),
    ),
    child: FestivalPicture(festival),
  );
}
