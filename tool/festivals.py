"""Makes assets/festivals out of the checked list of Event Counter.

    pip install pillow
    python tool/festivals.py folder-of-event-counter

Event Counter checks every date against published calendars, see its
docs/facts.md. This takes only what people plan money for, says what is new, and
fetches the pictures that are not here yet. Nothing is changed when the list is
the same, so it can be run as often as wanted. Pillow is only needed for a new
picture.

A new festival needs a line in KEPT or DAYS, a name in every language
(`festivalName` in lib/ui/festival_look.dart, whose test says what is missing),
and other ways to write it in lib/domain/festivals.dart.
"""

import json
import sys
from pathlib import Path

APP = Path(__file__).resolve().parent.parent
FOLDER = APP / 'assets' / 'festivals'
FILE = FOLDER / 'festivals.json'

# The first year is one that people have occasions of already. The last one is
# where the list of Event Counter ends.
FIRST, LAST = 2026, 2040
SIZE = 144

GROUPS = ('telugu tamil kannada malayalam marathi bengali hindi sikh islam '
          'christian buddhist jain india world').split()

# Festivals of the Moon and the Sun. Left out is what few people know, and what
# belongs to a larger one, such as the day before Diwali.
KEPT = '''
    ugadi gudi-padwa rama-navami mahavir-jayanti akshaya-tritiya buddha-purnima
    rath-yatra bonalu varalakshmi-vratam raksha-bandhan janmashtami
    hartalika-teej ganesh-chaturthi bathukamma navratri durga-puja dasara
    karwa-chauth diwali bhai-dooj chhath-puja guru-nanak-jayanti
    guru-gobind-singh-jayanti vasant-panchami maha-shivaratri holi sankranti
    pongal tamil-new-year vishu vaisakhi pohela-boishakh onam ramadan
    eid-al-fitr eid-al-adha ashura milad good-friday easter lunar-new-year
    hanukkah parsi-new-year mothers-day fathers-day
'''.split()

# One great day of each faith is a holiday in all of India, so everybody who
# wants the festivals of India gets it.
FOR_ALL = {'eid-al-fitr', 'christmas', 'guru-nanak-jayanti', 'buddha-purnima',
           'mahavir-jayanti'}

# Days that are the same every year, by their title in the list.
DAYS = {
    "New Year's Day": 'new-year',
    'Republic Day of India': 'republic-day',
    "Valentine's Day": 'valentines-day',
    "International Women's Day": 'womens-day',
    'Ambedkar Jayanti': 'ambedkar-jayanti',
    'Maharashtra Day': 'maharashtra-day',
    'Telangana Formation Day': 'telangana-day',
    'Independence Day of India': 'independence-day',
    "Teachers' Day in India": 'teachers-day',
    'Kannada Rajyotsava': 'kannada-rajyotsava',
    'Kerala Piravi': 'kerala-piravi',
    "Children's Day in India": 'childrens-day',
    'Christmas': 'christmas',
}

# Where a list of single events begins with this, it is a festival that comes
# once in some years.
RARE = ('pushkaralu-', 'kumbh-', 'medaram-jatara', 'mahamaham',
        'mahamastakabhisheka')

OFFICIAL, EXPECTED, MONTH, YEAR = range(4)


def groups_of(key, names):
    names = [g for g in names.split() if g in GROUPS]
    assert names, key
    if key in FOR_ALL and 'india' not in names:
        names.append('india')
    return ' '.join(names)


def level_of(start, end, is_exact, is_official):
    if is_exact:
        return OFFICIAL if is_official else EXPECTED
    return MONTH if start // 100 == end // 100 else YEAR


def festivals(facts):
    """[key, groups, picture, weight, days, by the Moon, years between two,
    announced until, source, dates]. A date is a number such as 20270407, or 1225
    for every year, or [first, last, level, source]."""
    assert facts['form'] == 1, 'The form of the list has changed'
    rows = {}
    for (key, _, _, groups, picture, weight, days, moon, _, source, until,
         dates) in facts['series']:
        if key in KEPT:
            rows[key] = [key, groups_of(key, groups), picture, weight, days,
                         moon, 1, until, source,
                         [d for d in dates if FIRST <= d // 10000 <= LAST]]
    assert set(KEPT) == set(rows), set(KEPT) - set(rows)

    for day, title, _, picture, weight, groups, _ in facts['year']:
        if key := DAYS.get(title):
            rows[key] = [key, groups_of(key, groups), picture, weight, 1, 0, 1,
                         LAST * 10000 + 1231, '', [day]]
    assert set(DAYS.values()) <= set(rows), set(DAYS.values()) - set(rows)

    for (key, _, start, end, is_exact, is_official, _, _, picture, _, groups,
         every, source) in facts['events']:
        if not key.startswith(RARE) or not FIRST <= start // 10000 <= LAST:
            continue
        end = end or start
        assert every > 1, key
        row = rows.setdefault(key, [key, groups_of(key, groups), picture, 3, 0,
                                    0, every, 0, '', []])
        row[-1].append([start, end,
                        level_of(start, end, is_exact, is_official), source])
    for row in rows.values():
        assert row[-1], row[0]
        row[-1].sort(key=lambda d: d if isinstance(d, int) else d[0])
    return list(rows.values())


def write(made):
    def small(value):
        return json.dumps(value, ensure_ascii=False, separators=(',', ':'))
    head = {k: v for k, v in made.items() if k != 'festivals'}
    text = (small(head)[:-1] + ',\n"festivals":[\n'
            + ',\n'.join(small(row) for row in made['festivals']) + ']}\n')
    # Larger ones are read apart from the app, which takes a moment.
    assert len(text.encode()) < 50 * 1024
    FILE.write_text(text, encoding='utf-8', newline='\n')


def report(old, new):
    """What is not as it was, so that a person can look at it."""
    before = {row[0]: row for row in old.get('festivals', [])}
    after = {row[0]: row for row in new['festivals']}
    for key in sorted({*before, *after}):
        if key not in after:
            print(f'  gone: {key}')
        elif key not in before:
            print(f'  new: {key}')
        elif before[key] != after[key]:
            gone = [d for d in before[key][-1] if d not in after[key][-1]]
            come = [d for d in after[key][-1] if d not in before[key][-1]]
            print(f'  changed: {key}, {gone} became {come}')


def fetch_pictures(rows, folder):
    wanted = {row[2] for row in rows}
    for name in sorted(wanted):
        target = FOLDER / f'{name}.webp'
        if target.exists():
            continue
        from PIL import Image
        with Image.open(folder / f'{name}.webp') as picture:
            picture.convert('RGBA').resize((SIZE, SIZE), Image.LANCZOS).save(
                target, quality=88, method=6)
        print(f'  picture: {name}')
    for file in FOLDER.glob('*.webp'):
        if file.stem not in wanted:
            file.unlink()
            print(f'  picture gone: {file.stem}')


def main():
    other = Path(sys.argv[1])
    facts = json.loads((other / 'assets/facts/facts.json').read_text('utf-8'))
    rows = festivals(facts)
    made = {'form': 1, 'version': facts['version'], 'first': FIRST,
            'last': LAST, 'festivals': rows}
    FOLDER.mkdir(exist_ok=True)
    old = json.loads(FILE.read_text('utf-8')) if FILE.exists() else {}
    if {**old, 'version': 0} == {**made, 'version': 0}:
        print('Nothing has changed.')
    else:
        report(old, made)
        write(made)
    fetch_pictures(rows, other / 'assets/fluent')
    print(f'{len(rows)} festivals, {FILE.stat().st_size} bytes')


if __name__ == '__main__':
    main()
