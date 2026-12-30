import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/festivals.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/occasions.dart';
import 'package:spendlight/l10n/app_localizations.dart';
import 'package:spendlight/ui/festival_look.dart';

final _file = File('assets/festivals/festivals.json');

void main() {
  final list = FestivalList.fromJson(jsonDecode(_file.readAsStringSync()));
  final names = FestivalNames({
    for (final festival in list.festivals)
      festival.key: [
        for (final locale in Texts.supportedLocales)
          ?festivalName(lookupTexts(locale), festival.key),
      ],
  });
  final today = Day(2027, 4, 12);

  FestivalMatch? match(
    String name,
    Day start, {
    Day? end,
    OccasionKind kind = OccasionKind.festival,
    String? linked,
  }) => matchFestival(
    name: name,
    kind: kind,
    start: start,
    end: end,
    list: list,
    names: names,
    linked: linked,
  );

  Day dayOf(String key, int year) =>
      list[key]!.dates.firstWhere((d) => d.start.year == year).start;

  group('the list', () {
    test('has the days that were announced, and those to 2040', () {
      expect(dayOf('ugadi', 2027), Day(2027, 4, 7));
      expect(dayOf('diwali', 2027), Day(2027, 10, 29));
      expect(dayOf('maha-shivaratri', 2027), Day(2027, 3, 6));
      expect(dayOf('christmas', 2040), Day(2040, 12, 25));
      final godavari = list['pushkaralu-godavari']!;
      expect(godavari.dates.first.start, Day(2027, 6, 26));
      expect(godavari.dates.first.end, Day(2027, 7, 7));
      expect(godavari.every, 12);
      expect(list.last, 2040);
    });

    test('says how certain each day is', () {
      DateCertainty of(String key, int year) =>
          list[key]!.dates.firstWhere((d) => d.start.year == year).certainty;
      expect(of('diwali', 2027), DateCertainty.official);
      expect(of('diwali', 2030), DateCertainty.expected);
      expect(of('christmas', 2039), DateCertainty.official);
      expect(of('pushkaralu-krishna', 2028), DateCertainty.month);
      expect(of('kumbh-haridwar', 2033), DateCertainty.year);
      expect(list['eid-al-fitr']!.isByMoon, isTrue);
    });

    test('is whole: every one in order, with a name, a picture and costs', () {
      // Read at once and not apart from the app.
      expect(_file.lengthSync(), lessThan(50 * 1024));
      expect({
        for (final f in list.festivals) f.key,
      }, hasLength(list.festivals.length));
      final pictures = {
        for (final file in Directory('assets/festivals').listSync())
          file.uri.pathSegments.last,
      };
      expect(pictures, {
        'festivals.json',
        for (final f in list.festivals) '${f.picture}.webp',
      });
      for (final festival in list.festivals) {
        expect(festival.groups, isNotEmpty, reason: festival.key);
        expect(costsFor(festival), isNotEmpty, reason: festival.key);
        for (final (index, date) in festival.dates.indexed) {
          expect(date.end >= date.start, isTrue, reason: festival.key);
          if (index > 0) {
            expect(
              date.start > festival.dates[index - 1].start,
              isTrue,
              reason: '${festival.key} ${date.start}',
            );
          }
        }
        for (final locale in Texts.supportedLocales) {
          final name = festivalName(lookupTexts(locale), festival.key);
          expect(name, isNotNull, reason: festival.key);
          // With the year it still fits the field for a name.
          expect(
            name!.length,
            lessThanOrEqualTo(35),
            reason: '$locale ${festival.key}',
          );
        }
      }
    });

    test('has no two names for one word in a language', () {
      for (final locale in Texts.supportedLocales) {
        final seen = <String, String>{};
        for (final festival in list.festivals) {
          final name = festivalName(lookupTexts(locale), festival.key)!;
          expect(seen[name], isNull, reason: '$locale $name');
          seen[name] = festival.key;
        }
      }
    });

    test('a name of a newer list is no name', () {
      expect(festivalName(lookupTexts(const Locale('en')), 'new'), isNull);
    });
  });

  group('whose festivals', () {
    test('follow the language until they are chosen', () {
      expect(usualGroups('te'), {FestivalGroup.telugu, FestivalGroup.india});
      expect(usualGroups('en'), {FestivalGroup.india});
    });

    test('are read forgivingly', () {
      expect(festivalGroupsFrom(null), isNull);
      expect(festivalGroupsFrom(<Object?>[]), isEmpty);
      expect(festivalGroupsFrom(['tamil', 'mars', 3]), {FestivalGroup.tamil});
      expect(festivalGroupsFrom(['mars']), isNull);
    });
  });

  group('an occasion', () {
    test('is found by its name, in any language and spelling', () {
      for (final (name, key) in [
        ('Diwali 2027', 'diwali'),
        ('deepavali', 'diwali'),
        ('దీపావళి 2027', 'diwali'),
        ('दीपावली', 'diwali'),
        ('Diwali at home', 'diwali'),
        ('Tamil New Year', 'tamil-new-year'),
        ('Dussehra', 'dasara'),
        ('Vinayaka Chavithi', 'ganesh-chaturthi'),
      ]) {
        expect(match(name, dayOf(key, 2027))?.festival.key, key, reason: name);
      }
      for (final name in ['Diwakar', 'Office party', '2027', '']) {
        expect(match(name, Day(2027, 10, 29)), isNull, reason: name);
      }
      // A wedding is never one, and a trip only when that is all of its name.
      expect(
        match('Holi', Day(2027, 3, 22), kind: OccasionKind.wedding),
        isNull,
      );
      expect(
        match('Goa for Diwali', Day(2027, 10, 29), kind: OccasionKind.trip),
        isNull,
      );
    });

    test('with only "Eid" is the one that is near', () {
      expect(match('Eid', Day(2027, 3, 11))?.festival.key, 'eid-al-fitr');
      expect(match('Eid 2027', Day(2027, 5, 17))?.festival.key, 'eid-al-adha');
    });

    test('belongs to the year in its name', () {
      expect(
        match('Diwali 2027', Day(2027, 11, 17))?.date?.start,
        Day(2027, 10, 29),
      );
      expect(match('Diwali 2028', Day(2027, 10, 29))?.date, isNull);
      expect(
        match(
          'New Year 2027',
          Day(2026, 12, 31),
          end: Day(2027, 1, 1),
        )?.date?.start,
        Day(2027, 1, 1),
      );
    });

    test('far from the festival is something else, also with a year', () {
      for (final (name, day) in [
        ('Navratri 2027', Day(2027, 4, 7)),
        ('Navratri', Day(2026, 3, 19)),
        ('Diwali', Day(2027, 4, 20)),
        ('Saraswati Puja 2027', Day(2027, 10, 8)),
        ('Nowruz 2027', Day(2027, 3, 21)),
      ]) {
        expect(match(name, day), isNull, reason: name);
      }
      expect(
        match('Saraswati Puja 2027', Day(2027, 2, 11))?.festival.key,
        'vasant-panchami',
      );
    });

    test('is known also before and after the years of the list', () {
      for (final (name, day) in [
        ('Diwali 2025', Day(2025, 10, 20)),
        ('Onam 2036', Day(2036, 9, 3)),
        ('New Year 2025', Day(2024, 12, 31)),
        ('Eid al-Fitr 2022', Day(2022, 5, 3)),
      ]) {
        final found = match(name, day);
        expect(found, isNotNull, reason: name);
        expect(found!.date, isNull, reason: name);
      }
    });

    test('with a name of another day is not the festival', () {
      for (final (name, day) in [
        ("New Year's Eve", Day(2026, 12, 31)),
        ("New Year's Eve 2027", Day(2027, 12, 31)),
        ('New Year\u2019s Eve party', Day(2027, 12, 31)),
        ('Christmas Eve 2027', Day(2027, 12, 24)),
        ('Lohri 2027', Day(2027, 1, 13)),
        ('Ayudha Puja 2027', Day(2027, 10, 8)),
        ('Chaitra Navratri 2027', Day(2027, 4, 7)),
        ('Rang Panchami 2027', Day(2027, 3, 27)),
        ('Gujarati New Year 2027', Day(2027, 10, 30)),
        ('Marathi New Year', Day(2027, 4, 7)),
        ('Dev Diwali 2027', Day(2027, 11, 13)),
        ('देव दीपावली 2027', Day(2027, 11, 13)),
        ('Choti Diwali 2027', Day(2027, 10, 28)),
        ('छोटी दिवाली', Day(2027, 10, 28)),
        ('Mattu Pongal 2027', Day(2027, 1, 16)),
        ('Ganpati visarjan', Day(2027, 9, 14)),
      ]) {
        expect(match(name, day), isNull, reason: name);
      }
      expect(match('Our Diwali', Day(2027, 10, 29))?.date, isNotNull);
    });

    test('stays what it was planned as, whatever it is called', () {
      expect(
        match('At my aunt', Day(2027, 10, 29), linked: 'diwali')?.date?.start,
        Day(2027, 10, 29),
      );
      expect(match('At my aunt', Day(2027, 10, 29), linked: 'gone'), isNull);
    });
  });

  group('another day is offered', () {
    Day? better(String name, Day start, {Day? end, Day? now}) => betterDate(
      match(name, start, end: end),
      start: start,
      end: end,
      today: now ?? today,
    )?.start;

    test('where the list has another one', () {
      expect(better('Diwali 2027', Day(2027, 11, 8)), Day(2027, 10, 29));
    });

    test('and not where the festival is within its days', () {
      expect(better('Diwali 2027', Day(2027, 10, 29)), isNull);
      expect(
        better('Diwali 2027', Day(2027, 10, 27), end: Day(2027, 10, 31)),
        isNull,
      );
    });

    test('and not for some days of a longer festival', () {
      for (final (name, start, end) in [
        ('Durga Puja 2027', Day(2027, 10, 7), Day(2027, 10, 9)),
        ('Navratri', Day(2027, 10, 7), null),
        ('Kumbh Mela, Haridwar', Day(2027, 4, 14), Day(2027, 4, 18)),
        ('Godavari Pushkaralu 2027', Day(2027, 7, 1), Day(2027, 7, 2)),
      ]) {
        expect(match(name, start, end: end)?.date, isNotNull, reason: name);
        expect(better(name, start, end: end), isNull, reason: name);
      }
      // The day after it is wrong.
      expect(better('Durga Puja 2027', Day(2027, 10, 10)), Day(2027, 10, 5));
    });

    test('and not for the evening before the new year', () {
      expect(better('New Year party 2028', Day(2027, 12, 31)), isNull);
      expect(better('New Year 2028', Day(2027, 12, 30)), Day(2028, 1, 1));
    });

    test('and not for a day more or less that nobody is sure of', () {
      expect(better('Eid al-Adha 2027', Day(2027, 5, 18)), isNull);
      expect(better('Eid al-Adha 2027', Day(2027, 5, 21)), Day(2027, 5, 17));
      expect(better('Diwali 2028', Day(2028, 10, 18)), isNull);
      expect(better('Diwali 2027', Day(2027, 10, 30)), Day(2027, 10, 29));
    });

    test('and not for the past, or where only a month is known', () {
      expect(
        better('Diwali 2027', Day(2027, 11, 8), now: Day(2027, 10, 30)),
        isNull,
      );
      expect(better('Krishna Pushkaralu 2028', Day(2028, 1, 1)), isNull);
    });
  });

  group('the next one', () {
    ({Day start, Day? end, String name}) next(
      String name,
      Day start, {
      Day? end,
      Day? now,
    }) {
      final now0 = now ?? today;
      final found = match(name, start, end: end);
      final date = nextFestival(found, start: start, today: now0);
      return nextOccasion(
        name: name,
        start: start,
        end: end,
        today: now0,
        festival: date == null
            ? null
            : dayLike(date, before: found?.date, start: start, end: end),
      );
    }

    test('is on its own day, and not on the same one a year later', () {
      expect(next('Diwali 2026', Day(2026, 11, 8)), (
        start: Day(2027, 10, 29),
        end: null,
        name: 'Diwali 2027',
      ));
    });

    test('begins as long before the festival as the last one', () {
      expect(next('Diwali 2026', Day(2026, 11, 6), end: Day(2026, 11, 10)), (
        start: Day(2027, 10, 27),
        end: Day(2027, 10, 31),
        name: 'Diwali 2027',
      ));
      // But a wrong day is not taken along.
      expect(next('Diwali 2026', Day(2026, 11, 18)).start, Day(2027, 10, 29));
    });

    test('skips years that are over, and keeps "New Year 2027"', () {
      expect(next('Holi 2026', Day(2026, 3, 4)).start, Day(2028, 3, 11));
      expect(next('New Year 2027', Day(2026, 12, 31), end: Day(2027, 1, 1)), (
        start: Day(2027, 12, 31),
        end: Day(2028, 1, 1),
        name: 'New Year 2028',
      ));
    });

    test('has the same days of a longer festival', () {
      expect(next('Durga Puja 2027', Day(2027, 10, 7), end: Day(2027, 10, 9)), (
        start: Day(2028, 9, 26),
        end: Day(2028, 9, 28),
        name: 'Durga Puja 2028',
      ));
    });

    test('of another day than the festival is a year later', () {
      expect(next('Lohri 2027', Day(2027, 1, 13)).start, Day(2028, 1, 13));
      for (final name in ["New Year's Eve", 'New Year party']) {
        expect(next(name, Day(2026, 12, 31)).start, Day(2027, 12, 31));
      }
    });

    test('of a rare one is twelve years later', () {
      final found = next(
        'Godavari Pushkaralu 2027',
        Day(2027, 6, 26),
        now: Day(2027, 8, 1),
      );
      expect(
        (found.start.year, found.name),
        (2039, 'Godavari Pushkaralu 2039'),
      );
    });

    test('without a festival is as it was', () {
      expect(next('Office party', Day(2027, 2, 1)).start, Day(2028, 2, 1));
      expect(next('Diwali 2040', Day(2040, 11, 4), now: Day(2040, 12, 1)), (
        start: Day(2041, 11, 4),
        end: null,
        name: 'Diwali 2041',
      ));
    });
  });
}
