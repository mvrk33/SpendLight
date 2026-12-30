/// Festivals and great days with their dates, and which of the user's own
/// occasions is one of them.
///
/// The dates come from `assets/festivals/festivals.json`, which
/// `tool/festivals.py` makes. Nothing here ever changes an occasion.
library;

import 'calendar.dart';
import 'indian_letters.dart';
import 'models.dart';
import 'note_key.dart';
import 'occasions.dart';

/// Whose festival it is. The names are stored.
enum FestivalGroup {
  telugu,
  tamil,
  kannada,
  malayalam,
  marathi,
  bengali,
  hindi,
  sikh,
  islam,
  christian,
  buddhist,
  jain,
  india,
  world,
}

/// How much is known about a date, in the order of the numbers in the file.
enum DateCertainty {
  /// Announced by a government or published in calendars.
  official,

  /// Worked out, and nobody has announced it yet.
  expected,

  /// Only the month is known.
  month,

  /// Only the year is known.
  year,
}

/// One time a festival comes.
final class FestivalDate {
  const FestivalDate({
    required this.start,
    required this.end,
    required this.certainty,
    required this.source,
  });

  final Day start;

  /// The last day of it. Of a month or a year when no more is known.
  final Day end;
  final DateCertainty certainty;

  /// The page it was taken from. Empty for a day that is the same every year.
  final String source;

  /// Whether the day is known, and not only the month or the year.
  bool get hasDay =>
      certainty == DateCertainty.official ||
      certainty == DateCertainty.expected;

  @override
  bool operator ==(Object other) =>
      other is FestivalDate &&
      other.start == start &&
      other.end == end &&
      other.certainty == certainty &&
      other.source == source;

  @override
  int get hashCode => Object.hash(start, end, certainty, source);
}

final class Festival {
  const Festival({
    required this.key,
    required this.groups,
    required this.picture,
    required this.weight,
    required this.isByMoon,
    required this.every,
    required this.dates,
  });

  /// Stays the same for good, because it is stored with occasions.
  final String key;
  final Set<FestivalGroup> groups;

  /// The name of its picture in `assets/festivals`.
  final String picture;

  /// 3 for the greatest.
  final int weight;

  /// Begins when the new Moon is seen, so its day is never quite certain before.
  final bool isByMoon;

  /// How many years there are between two of them.
  final int every;

  /// In their order.
  final List<FestivalDate> dates;

  bool get isRare => every > 1;

  /// Nearly all of the money goes into getting there.
  bool get isJourney => key.startsWith('pushkaralu-') || isRare;
}

/// Every festival the app knows.
final class FestivalList {
  const FestivalList(this.festivals, {required this.last});

  /// Reads what `tool/festivals.py` wrote.
  factory FestivalList.fromJson(Object? json) {
    final file = json! as Map<String, Object?>;
    if (file['form'] != 1) throw const FormatException('Another form');
    final (first, last) = (file['first']! as int, file['last']! as int);
    return FestivalList([
      for (final row in (file['festivals']! as List).cast<List<Object?>>())
        _festival(row, first, last),
    ], last: last);
  }

  static const none = FestivalList([], last: 0);

  static Festival _festival(List<dynamic> row, int first, int last) {
    final [
      String key,
      String groups,
      String picture,
      int weight,
      int days,
      int moon,
      int every,
      int until,
      String source,
      List<Object?> dates,
    ] = row;
    FestivalDate one(int number) {
      final start = _day(number);
      return FestivalDate(
        start: start,
        end: start.addDays(days - 1),
        certainty: number <= until
            ? DateCertainty.official
            : DateCertainty.expected,
        source: source,
      );
    }

    return Festival(
      key: key,
      groups: {
        for (final name in groups.split(' ')) FestivalGroup.values.byName(name),
      },
      picture: picture,
      weight: weight,
      isByMoon: moon == 1,
      every: every,
      dates: [
        for (final date in dates)
          ...switch (date) {
            // The same day every year.
            final int number when number < 10000 => [
              for (var year = first; year <= last; year++)
                one(year * 10000 + number),
            ],
            final int number => [one(number)],
            [
              final int start,
              final int end,
              final int level,
              final String at,
            ] =>
              [
                FestivalDate(
                  start: _day(start),
                  end: _day(end),
                  certainty: DateCertainty.values[level],
                  source: at,
                ),
              ],
            _ => throw FormatException('Not a date', '$date'),
          },
      ],
    );
  }

  static Day _day(int number) =>
      Day(number ~/ 10000, number ~/ 100 % 100, number % 100);

  final List<Festival> festivals;

  /// The last year with dates.
  final int last;

  Festival? operator [](String? key) =>
      festivals.where((festival) => festival.key == key).firstOrNull;
}

/// Which groups are chosen. Null as long as nobody has chosen, and what a newer
/// version wrote is left out.
Set<FestivalGroup>? festivalGroupsFrom(Object? stored) {
  if (stored is! List) return null;
  final names = FestivalGroup.values.asNameMap();
  final groups = {for (final name in stored) ?names[name]};
  // An empty list is a choice. A list of nothing but strangers is not.
  return groups.isEmpty && stored.isNotEmpty ? null : groups;
}

/// Until somebody chooses: what the language says, and what all of India keeps.
Set<FestivalGroup> usualGroups(String language) => {
  ?switch (language) {
    'te' => FestivalGroup.telugu,
    'ta' => FestivalGroup.tamil,
    'kn' => FestivalGroup.kannada,
    'ml' => FestivalGroup.malayalam,
    'mr' => FestivalGroup.marathi,
    'bn' => FestivalGroup.bengali,
    'hi' => FestivalGroup.hindi,
    'pa' => FestivalGroup.sikh,
    _ => null,
  },
  FestivalGroup.india,
};

// Which occasion is which festival

/// How people write them besides the names the app has in its languages. One
/// that means two festivals stands at both, and the date decides. The day before
/// or after a festival is not one of its names: Lohri, Ayudha Puja and New Year's
/// Eve have days of their own.
const _otherNames = {
  'ugadi': ['Yugadi', 'Telugu New Year'],
  'gudi-padwa': ['Gudhi Padwa'],
  'rama-navami': ['Sri Rama Navami', 'Ram Navami', 'Ramnavami'],
  'akshaya-tritiya': ['Akha Teej', 'Akshaya Tritiyai', 'अक्षय तृतीया'],
  'buddha-purnima': ['Vesak', 'Buddha Jayanti'],
  'rath-yatra': ['Ratha Yatra', 'Rathyatra', 'Jagannath Rath Yatra'],
  'varalakshmi-vratam': ['Varamahalakshmi', 'Varalakshmi Puja'],
  'raksha-bandhan': ['Rakhi', 'Rakhi Purnima', 'Rakshabandhan', 'राखी', 'రాఖీ'],
  'janmashtami': [
    'Krishna Janmashtami',
    'Krishnashtami',
    'Gokulashtami',
    'Krishna Jayanthi',
  ],
  'hartalika-teej': ['Teej'],
  'ganesh-chaturthi': [
    'Vinayaka Chavithi',
    'Vinayaka Chaturthi',
    'Vinayagar Chaturthi',
    'Ganesh Chaturti',
    'Ganeshotsav',
    'Ganpati',
    'Ganapati',
    'गणपति',
    'गणपती',
    'గణేష్ చతుర్థి',
  ],
  'navratri': ['Navaratri', 'Navarathri', 'Sharad Navratri', 'Golu'],
  'durga-puja': ['Durga Pooja', 'Durgapuja', 'Pujo', 'দুর্গাপূজা'],
  'dasara': [
    'Dussehra',
    'Dashara',
    'Vijayadashami',
    'Vijaya Dashami',
    'विजयादशमी',
    'విజయదశమి',
  ],
  'karwa-chauth': ['Karva Chauth'],
  'diwali': [
    'Deepavali',
    'Divali',
    'Dipawali',
    'Deepawali',
    'दीपावली',
    'दीवाली',
  ],
  'bhai-dooj': ['Bhaubeej', 'Bhai Phonta', 'Bhai Duj', 'Bhai Bij'],
  'chhath-puja': ['Chhath', 'Chhat Puja', 'Chath Puja', 'छठ'],
  'guru-nanak-jayanti': ['Gurpurab', 'Guru Purab', 'Guru Nanak Gurpurab'],
  'guru-gobind-singh-jayanti': ['Gurpurab', 'Guru Purab'],
  'vasant-panchami': ['Basant Panchami', 'Saraswati Puja', 'सरस्वती पूजा'],
  'maha-shivaratri': [
    'Shivaratri',
    'Shivratri',
    'Mahashivratri',
    'Maha Shivratri',
    'Sivarathri',
    'शिवरात्रि',
    'శివరాత్రి',
  ],
  'holi': ['Dhulandi'],
  'sankranti': [
    'Makar Sankranti',
    'Makara Sankranti',
    'Sankranthi',
    'Uttarayan',
    'संक्रांति',
    'ઉતરાયણ',
  ],
  'pongal': ['Thai Pongal'],
  'tamil-new-year': ['Puthandu', 'புத்தாண்டு'],
  'vaisakhi': ['Baisakhi'],
  'pohela-boishakh': ['Poila Boishakh', 'Bengali New Year', 'পহেলা বৈশাখ'],
  'onam': ['Thiruvonam', 'തിരുവോണം'],
  'ramadan': ['Ramzan', 'Ramazan', 'रमजान'],
  'eid-al-fitr': [
    'Eid',
    'Eid ul Fitr',
    'Eid al Fitr',
    'Ramzan Eid',
    'Ramzan',
    'ईद',
    'ঈদ',
    'ஈத்',
    'ஈத் பெருநாள்',
    'ఈద్',
    'ઈદ',
    'ಈದ್',
    'ഈദ്',
    'പെരുന്നാൾ',
    'ਈਦ',
  ],
  'eid-al-adha': [
    'Eid',
    'Bakrid',
    'Bakra Eid',
    'Bakri Eid',
    'Eid ul Adha',
    'Eid ul Zuha',
    'ईद',
    'ঈদ',
    'কোরবানির ঈদ',
    'ஈத்',
    'ஈத் பெருநாள்',
    'ఈద్',
    'ઈદ',
    'ಈದ್',
    'ഈദ്',
    'പെരുന്നാൾ',
    'ਈਦ',
  ],
  'ashura': ['Ashura', 'Moharram'],
  'milad': ['Eid Milad', 'Milad', 'Eid e Milad', 'Mawlid'],
  'easter': ['Easter Sunday'],
  'lunar-new-year': ['Chinese New Year'],
  'parsi-new-year': ['Navroz', 'Nowruz', 'Pateti'],
  'mothers-day': ['Mothers Day', 'Mother Day'],
  'fathers-day': ['Fathers Day', 'Father Day'],
  'new-year': ["New Year's Day", 'New Years', 'Happy New Year'],
  'valentines-day': ['Valentine Day', 'Valentines', 'Valentine'],
  'womens-day': ['Womens Day'],
  'telangana-day': ['Telangana Day'],
  'teachers-day': ['Teachers Day', 'Teacher Day'],
  'childrens-day': ['Childrens Day'],
  'christmas': ['Xmas', 'X-mas'],
  'medaram-jatara': ['Sammakka Saralamma Jatara', 'Sammakka Saralakka Jatara'],
};

/// Words that make another day of the festival whose name follows, such as "Dev
/// Diwali", which is two weeks later.
const _otherBefore = {
  // Navratri has four in a year.
  'chaitra', 'chaitri', 'vasant', 'vasanta', 'gupt', 'ashadha', //
  'magha', 'maghi', 'चैत्र', 'चैत्री', 'गुप्त', 'চৈত্র', 'ચૈત્ર', 'ચૈત્રી',
  'చైత్ర', 'ಚೈತ್ರ', 'ਚੇਤ', 'சைத்ர', 'ചൈത്ര',
  // Diwali and Holi
  'dev', 'deva', 'choti', 'chhoti', 'chota', 'chhota', 'little', //
  'small', 'देव', 'छोटी', 'छोटा', 'দেব', 'ছোট', 'દેવ', 'નાની', 'ਛੋਟੀ',
  'దేవ', 'చిన్న', 'ದೇವ', 'ಚಿಕ್ಕ', 'சின்ன',
  // Pongal
  'bhogi', 'mattu', 'maattu', 'kaanum', 'kanum', 'போகி', 'மாட்டு', 'மாட்டுப்',
  'காணும்',
  // Others that come more than once a year
  'masik', 'sawan', 'shravan', 'sankashti', 'sankashta', 'ganga', 'hariyali',
  'kajari', 'मासिक', 'सावन', 'संकष्टी', 'गंगा', 'हरियाली', 'कजरी',
  'mesha', 'karka', 'kark', 'tula', 'dhanu', 'dhanur', 'vrishabha', 'mithuna',
  // Christmas and Easter of another church
  'orthodox', 'coptic', 'armenian',
  // New years
  'gujarati', 'marathi', 'hindu', 'islamic', 'muslim', 'arabic', 'hijri',
  'punjabi', 'malayalam', 'assamese', 'odia', 'sindhi', 'nepali', 'jewish',
  'thai', 'tibetan', 'financial', 'गुजराती', 'मराठी', 'हिंदू', 'हिन्दू',
  'इस्लामी', 'ગુજરાતી', 'મરાઠી', 'હિન્દુ', 'હિંદુ', 'ਪੰਜਾਬੀ', 'മലയാളം', 'മലയാള',
  'తెలుగు', 'గుజరాతీ', 'మరాఠీ', 'తమిళ', 'ಮರಾಠಿ', 'ಗುಜರಾತಿ', 'হিন্দু',
};

/// The same for words that follow, not always at once: "New Year's Eve".
const _otherAfter = {
  'eve', 'visarjan', 'nimajjanam', 'immersion', 'padwa', 'monday', //
  'विसर्जन', 'বিসর্জন', 'વિસર્જન', 'నిమజ్జనం', 'ವಿಸರ್ಜನೆ', 'पाडवा',
};

/// Finds festivals by what people call them.
final class FestivalNames {
  /// [names] are those the app has, in each of its languages.
  FestivalNames(Map<String, Iterable<String>> names)
    : _keys = _byName({
        for (final MapEntry(:key, :value) in names.entries)
          key: [...value, ...?_otherNames[key]],
      });

  final Map<String, Set<String>> _keys;

  static final _before = {for (final word in _otherBefore) _plain(word)};
  static final _after = {for (final word in _otherAfter) _plain(word)};

  static Map<String, Set<String>> _byName(Map<String, List<String>> names) {
    final keys = <String, Set<String>>{};
    for (final MapEntry(key: festival, value: all) in names.entries) {
      for (final name in all) {
        final plain = _plain(name);
        if (plain.isNotEmpty) (keys[plain] ??= {}).add(festival);
      }
    }
    return keys;
  }

  /// Without the year, and written as people do without the dots.
  static String _plain(String name) => plainLetters(noteKey(name));

  /// The festivals that are called [name]. With [isPart] the name may have more
  /// words, such as "Diwali at home", and the longest name counts: "Tamil New
  /// Year" is not "New Year", and "Dev Diwali" is another day than Diwali.
  Set<String> find(String name, {bool isPart = false}) {
    final plain = _plain(name);
    if (_keys[plain] case final exact?) return exact;
    if (!isPart || plain.isEmpty) return const {};
    var longest = '';
    var found = const <String>{};
    for (final MapEntry(key: known, value: keys) in _keys.entries) {
      if (known.length <= longest.length || !' $plain '.contains(' $known ')) {
        continue;
      }
      longest = known;
      found = keys;
    }
    if (longest.isEmpty) return const {};
    final at = ' $plain '.indexOf(' $longest ');
    final before = plain.substring(0, at).trimRight().split(' ').last;
    final after = plain.substring(at + longest.length).split(' ');
    return _before.contains(before) || after.any(_after.contains)
        ? const {}
        : found;
  }
}

/// What an occasion is, and which time of it. [date] is null when it belongs to
/// none that the app knows.
typedef FestivalMatch = ({Festival festival, FestivalDate? date});

/// One that is only called like a festival, and is further away than this from
/// it, means something else: "Navratri" in spring. Enough for a day that was
/// taken over from the year before.
const _near = 20;

/// The same for one that was planned as this festival, without a year in its
/// name.
const _farthest = 120;

/// How much a festival can move within the years that the list does not have.
const _season = 30;

/// The next time of a yearly festival is never closer than this.
const _apart = 45;

/// Which festival an occasion is. [linked] is the one it was planned as, which
/// counts whatever it is called now. Null when it is none.
FestivalMatch? matchFestival({
  required String name,
  required OccasionKind kind,
  required Day start,
  required Day? end,
  required FestivalList list,
  required FestivalNames names,
  String? linked,
}) {
  final known = list[linked];
  final keys = known != null
      ? {known.key}
      : kind == OccasionKind.wedding
      ? const <String>{}
      : names.find(name, isPart: kind == OccasionKind.festival);
  final years = yearsIn(name);
  final last = end == null || end < start ? start : end;
  FestivalMatch? best;
  int? nearest;
  for (final festival in list.festivals) {
    if (!keys.contains(festival.key)) continue;
    if (known == null && !_isAtItsTime(festival, start, last)) continue;
    best ??= (festival: festival, date: null);
    // The year in the name says which one is meant, wherever the day is.
    final named = festival.dates.where((d) => years.contains(d.start.year));
    for (final date in named.isEmpty ? festival.dates : named) {
      final far = _between(start, last, date);
      if (known == null ? far > _near : named.isEmpty && far > _farthest) {
        continue;
      }
      if (nearest != null && far >= nearest) continue;
      nearest = far;
      best = (festival: festival, date: date);
    }
  }
  return best;
}

/// Whether the festival can be meant by one on these days. Before and after the
/// years of the list only the time of the year can tell.
bool _isAtItsTime(Festival festival, Day start, Day last) {
  if (festival.dates.isEmpty) return false;
  if (festival.dates.any((d) => _between(start, last, d) <= _near)) return true;
  final FestivalDate edge;
  if (last < festival.dates.first.start) {
    edge = festival.dates.first;
  } else if (start > festival.dates.last.end) {
    edge = festival.dates.last;
  } else {
    return false;
  }
  // The Moon moves some through the whole year, and the names of the rare ones
  // mean nothing else.
  if (festival.isByMoon || festival.isRare) return true;
  final year = edge.start.year;
  return [year - 1, year, year + 1].any(
    (year) =>
        Day.clamped(year, start.month, start.day).daysSince(edge.start).abs() <=
        _season,
  );
}

/// How many days lie between the days from [start] to [end] and [date].
int _between(Day start, Day end, FestivalDate date) => end < date.start
    ? date.start.daysSince(end)
    : start > date.end
    ? start.daysSince(date.end)
    : 0;

/// The day an occasion should rather be on, to be offered and never taken by
/// itself. Null when all is well, or when nothing certain can be said.
///
/// Whoever keeps a festival for longer includes its day, and whoever goes there
/// for only some of its days is right as well. One that the Moon decides was
/// perhaps put right by the user already.
FestivalDate? betterDate(
  FestivalMatch? match, {
  required Day start,
  required Day? end,
  required Day today,
}) {
  final date = match?.date;
  if (match == null || date == null || !date.hasDay) return null;
  if (date.start < today) return null;
  final last = end == null || end < start ? start : end;
  if (_isWithin(start, last, date)) return null;
  final allowed = match.festival.isByMoon
      ? 2
      : date.certainty == DateCertainty.expected
      ? 1
      : 0;
  return _between(start, last, date) <= allowed ? null : date;
}

/// Whether the days from [start] to [last] belong to [date]. A new year is
/// welcomed on the evening before.
bool _isWithin(Day start, Day last, FestivalDate date) =>
    _between(start, last, date) == 0 ||
    date.start.month == 1 &&
        date.start.day == 1 &&
        last.addDays(1) == date.start;

/// The next time of a festival after one that was on [start], and not over on
/// [today].
FestivalDate? nextFestival(
  FestivalMatch? match, {
  required Day start,
  required Day today,
}) {
  if (match == null) return null;
  final from = match.date?.start ?? start;
  return match.festival.dates
      .where((d) => d.start >= from.addDays(_apart) && d.end >= today)
      .firstOrNull;
}

/// Which day an occasion like the one from [start] to [end] begins on at the
/// time of [next]. Who begins two days before the festival, or on its third day,
/// does so again.
({Day day, Day was}) dayLike(
  FestivalDate next, {
  required FestivalDate? before,
  required Day start,
  required Day? end,
}) {
  final last = end == null || end < start ? start : end;
  final isRight =
      before != null &&
      before.hasDay &&
      next.hasDay &&
      _isWithin(start, last, before);
  return (
    day: next.start.addDays(isRight ? start.daysSince(before.start) : 0),
    was: isRight ? start : before?.start ?? start,
  );
}

/// Whether an occasion on [start] was before the time of [date], and not the
/// same one.
bool isBefore(FestivalDate date, Day start) =>
    start < date.start.addDays(-_apart);

/// What a festival usually needs. Only names to begin with, and any can be left
/// out.
List<StarterCost> costsFor(Festival festival) => switch (festival.key) {
  'diwali' => Starter.diwali.costs,
  'eid-al-fitr' || 'eid-al-adha' => Starter.eid.costs,
  'christmas' || 'easter' => Starter.christmas.costs,
  'durga-puja' => Starter.durgaPuja.costs,
  'onam' => Starter.onam.costs,
  'pongal' || 'sankranti' => Starter.pongal.costs,
  _ when festival.isJourney => const [
    StarterCost.tickets,
    StarterCost.stay,
    StarterCost.pujaItems,
    StarterCost.eatingOut,
    StarterCost.localTravel,
    StarterCost.charity,
  ],
  'mothers-day' ||
  'fathers-day' ||
  'valentines-day' ||
  'womens-day' ||
  'teachers-day' ||
  'childrens-day' ||
  'new-year' ||
  'lunar-new-year' => const [
    StarterCost.gifts,
    StarterCost.cake,
    StarterCost.eatingOut,
    StarterCost.travel,
  ],
  'republic-day' ||
  'independence-day' ||
  'maharashtra-day' ||
  'telangana-day' ||
  'kannada-rajyotsava' ||
  'kerala-piravi' ||
  'ambedkar-jayanti' => const [
    StarterCost.sweets,
    StarterCost.decorations,
    StarterCost.charity,
    StarterCost.travel,
  ],
  'ramadan' || 'ashura' || 'milad' => const [
    StarterCost.feast,
    StarterCost.charity,
    StarterCost.clothes,
    StarterCost.travel,
  ],
  'good-friday' || 'hanukkah' => const [
    StarterCost.feast,
    StarterCost.gifts,
    StarterCost.charity,
    StarterCost.travel,
  ],
  'holi' => const [
    StarterCost.sweets,
    StarterCost.feast,
    StarterCost.clothes,
    StarterCost.gifts,
    StarterCost.travel,
  ],
  'raksha-bandhan' || 'bhai-dooj' => const [
    StarterCost.gifts,
    StarterCost.sweets,
    StarterCost.clothes,
    StarterCost.travel,
  ],
  _ => const [
    StarterCost.pujaItems,
    StarterCost.flowers,
    StarterCost.sweets,
    StarterCost.clothes,
    StarterCost.gifts,
    StarterCost.travel,
  ],
};
