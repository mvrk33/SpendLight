import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/updates.dart';

import '../data/updates/fake_github.dart';

void main() {
  AppVersion version(String text) => AppVersion.tryParse(text)!;

  final github = UpdateSource.of(
    package: appPackage,
    installer: null,
    isForPlay: false,
  )!;

  group('versions', () {
    test('are in the right order', () {
      const inOrder = [
        '0.9.9',
        '1.0.0-1',
        '1.0.0-2',
        '1.0.0-10',
        '1.0.0-alpha',
        '1.0.0-alpha.1',
        '1.0.0-alpha.beta',
        '1.0.0-beta.2',
        '1.0.0-beta.11',
        '1.0.0-rc.1',
        '1.0.0',
        '1.0.1',
        '1.9.0',
        '1.10.0',
        '2.0.0-beta',
        '2.0.0',
        '10.0.0',
      ];
      for (var a = 0; a < inOrder.length; a++) {
        for (var b = 0; b < inOrder.length; b++) {
          expect(
            version(inOrder[a]).compareTo(version(inOrder[b])).sign,
            a.compareTo(b),
            reason: '${inOrder[a]} and ${inOrder[b]}',
          );
        }
      }
    });

    test('are written as they were read', () {
      for (final text in ['1.2.0', '1.2.0-beta.1']) {
        expect('${version(text)}', text);
        expect(version(text), version(text));
      }
    });

    test('must look like one', () {
      for (final odd in [
        '',
        '1',
        '1.2',
        '1.2.3.4',
        '01.2.3',
        '1.2.3-',
        '1.2.3-a..b',
        '1.2.3-../../x',
        '1.2.3+4',
        ' 1.2.3',
        '1.2.3\n',
        '-1.2.3',
        '1.2.9999999',
        '١.٢.٣',
      ]) {
        expect(AppVersion.tryParse(odd), isNull, reason: odd);
      }
    });
  });

  group('the source', () {
    UpdateSource? source({
      String package = appPackage,
      String? installer,
      bool isForPlay = false,
      String given = '',
    }) => UpdateSource.of(
      package: package,
      installer: installer,
      isForPlay: isForPlay,
      given: given,
    );

    test('is GitHub for the real app, whatever was given', () {
      for (final given in ['', 'https://example.com/feed']) {
        final found = source(given: given)!;
        expect(found.lists.map((list) => '$list'), [
          'https://github.com/mvrk33/spendlight/releases/download/updates/updates.json',
          'https://api.github.com/repos/mvrk33/spendlight/releases?per_page=10',
        ]);
        expect(found.lists.every(found.allows), isTrue);
        expect(found.isTest, isFalse);
      }
      expect(source(installer: 'com.android.packageinstaller'), isNotNull);
    });

    test('is nowhere when Google Play brings the updates', () {
      expect(source(installer: 'com.android.vending'), isNull);
      expect(source(isForPlay: true), isNull);
      expect(
        source(
          package: '$appPackage.check',
          isForPlay: true,
          given: 'http://10.0.2.2:8000/feed',
        ),
        isNull,
      );
    });

    test('is nowhere for the copy for checks, unless one was given', () {
      UpdateSource? check(String given) =>
          source(package: '$appPackage.check', given: given);
      expect(check(''), isNull);
      final found = check('http://10.0.2.2:8000/feed')!;
      expect(found.isTest, isTrue);
      expect('${found.lists.single}', 'http://10.0.2.2:8000/feed');
      expect(check('https://example.com/feed'), isNotNull);
      for (final odd in ['http://example.com/feed', 'file:///x', 'x', '::']) {
        expect(check(odd), isNull, reason: odd);
      }
    });

    test('is nowhere for a copy that somebody else built', () {
      expect(
        source(package: 'org.example.budget', given: 'https://example.com'),
        isNull,
      );
    });

    test('allows only GitHub, and only over https', () {
      for (final good in [
        'https://api.github.com/x',
        'https://github.com/x',
        'https://GitHub.com/x',
        'https://objects.githubusercontent.com/x',
        'https://release-assets.githubusercontent.com:443/x?y=z',
      ]) {
        expect(github.allows(Uri.parse(good)), isTrue, reason: good);
      }
      for (final bad in [
        'http://github.com/x',
        'https://github.com:8443/x',
        'https://github.com.example.com/x',
        'https://example.com/github.com',
        'https://notgithub.com/x',
        'https://gist.github.com/x',
        'https://githubusercontent.com/x',
        'https://evilgithubusercontent.com/x',
        'https://github.com@example.com/x',
        'https://user@github.com/x',
        'https://10.0.2.2/x',
        'http://10.0.2.2/x',
        'ftp://github.com/x',
        '/x',
      ]) {
        expect(github.allows(Uri.parse(bad)), isFalse, reason: bad);
      }
    });

    test('allows plain http only to the computer of an emulator', () {
      final test = source(
        package: '$appPackage.check',
        given: 'http://10.0.2.2:8000/feed',
      )!;
      expect(test.allows(Uri.parse('http://10.0.2.2:9000/x')), isTrue);
      expect(test.allows(Uri.parse('https://example.com/x')), isTrue);
      expect(test.allows(Uri.parse('http://example.com/x')), isFalse);
      expect(test.allows(Uri.parse('http://10.0.2.20/x')), isFalse);
    });
  });

  group('the newest update', () {
    NewestUpdate newest(
      Object? releases, {
      String running = '1.1.0',
      List<String> abis = const ['arm64-v8a', 'armeabi-v7a'],
    }) => newestUpdate(
      releases,
      running: version(running),
      abis: abis,
      source: github,
    );

    String? found(Object? releases) => newest(releases).release?.file.name;

    test('is the highest version, wherever it stands', () {
      final releases = [
        releaseJson('1.9.0'),
        releaseJson('1.10.0'),
        releaseJson('1.2.0'),
      ];
      final release = newest(releases).release!;
      expect('${release.version}', '1.10.0');
      expect(release.notes, '## New in 1.10.0\n- One thing');
      expect(release.file.size, 3);
      expect(
        release.pageUrl,
        'https://github.com/mvrk33/spendlight/releases/tag/v1.10.0',
      );
    });

    test('is never the same or an older one', () {
      for (final other in ['1.1.0', '1.0.9', '1.1.0-beta', '0.9.0']) {
        final result = newest([releaseJson(other)]);
        expect(result, (release: null, passedOver: null), reason: other);
      }
      expect(newest(const <Object?>[]).release, isNull);
    });

    test('is never a draft', () {
      expect(
        found([releaseJson('1.2.0', change: (r) => r['draft'] = true)]),
        isNull,
      );
    });

    test('has the file for the first kind of phone there is one for', () {
      final all = [releaseJson('1.2.0')];
      expect(found(all), 'spendlight-1.2.0-arm64.apk');
      expect(
        newest(all, abis: ['armeabi-v7a', 'armeabi']).release!.file.name,
        'spendlight-1.2.0-older-phones.apk',
      );
      expect(
        newest(all, abis: ['x86_64', 'arm64-v8a']).release!.file.name,
        'spendlight-1.2.0-emulator.apk',
      );
      expect(
        found([
          releaseJson('1.2.0', kinds: ['older-phones']),
        ]),
        'spendlight-1.2.0-older-phones.apk',
      );
    });

    test('is never a pre-release', () {
      final trial = releaseJson(
        '1.3.0',
        change: (release) => release['prerelease'] = true,
      );
      expect(newest([trial]), (release: null, passedOver: null));
      final result = newest([trial, releaseJson('1.2.0')]);
      expect('${result.release!.version}', '1.2.0');
    });

    test('says when there is none for this phone', () {
      final releases = [
        releaseJson('1.3.0', kinds: ['arm64']),
        releaseJson('1.2.0', kinds: ['arm64']),
      ];
      final result = newest(releases, abis: ['armeabi-v7a']);
      expect(result.release, isNull);
      expect(result.passedOver, version('1.3.0'));
      expect(newest(releases, abis: const []).release, isNull);
    });

    test('is the one before when the latest has no sound file', () {
      final result = newest([
        releaseJson('1.3.0', kinds: const []),
        releaseJson('1.2.0'),
      ]);
      expect('${result.release!.version}', '1.2.0');
      expect(result.passedOver, isNull);
    });

    test('needs a checksum, a size and an address that make sense', () {
      final odd = <String, List<Object?>>{
        'digest': [
          null,
          '',
          5,
          'sha256:',
          'sha256:abc',
          'md5:${'a' * 64}',
          'sha256:${'g' * 64}',
          'sha256:${'a' * 65}',
        ],
        'size': [null, 0, -1, '3', 3.5, largestUpdate + 1],
        'browser_download_url': [
          null,
          5,
          '',
          '::',
          'http://github.com/x.apk',
          'https://example.com/x.apk',
          'file:///x.apk',
        ],
      };
      for (final MapEntry(:key, :value) in odd.entries) {
        for (final bad in value) {
          final result = newest([
            releaseJson('1.2.0', changeAsset: (asset) => asset[key] = bad),
          ]);
          expect(result.release, isNull, reason: '$key: $bad');
          expect(result.passedOver, version('1.2.0'), reason: '$key: $bad');
        }
      }
    });

    test('does not stumble over odd parts of the answer', () {
      final releases = [
        null,
        5,
        'x',
        const <Object?>[],
        const <String, Object?>{},
        for (final tag in [null, 7, '', 'v', '1.9.0', 'v1.9', 'v../..'])
          releaseJson('1.9.0', change: (r) => r['tag_name'] = tag),
        for (final assets in [
          null,
          'x',
          const {'a': 1},
          [null, 3, <Object?>[], <String, Object?>{}],
        ])
          releaseJson('1.9.0', change: (r) => r['assets'] = assets),
        releaseJson('1.2.0', change: (r) => r['body'] = 12),
      ];
      final release = newest(releases).release!;
      expect('${release.version}', '1.2.0');
      expect(release.notes, '');
    });

    test('refuses an answer that is no list', () {
      for (final odd in [null, 'x', 1, const <String, Object?>{}]) {
        expect(() => newest(odd), throwsFormatException);
      }
    });

    test('has notes of a length that a page can show', () {
      final release = newest([
        releaseJson('1.2.0', change: (r) => r['body'] = '🪔' * 300000),
      ]).release!;
      expect(release.notes.length, lessThan(21000));
      expect(release.notes, endsWith('🪔…'));
    });

    test('is checked again when it is read back', () {
      final stored = newest([releaseJson('1.2.0')]).release!.toStored();
      final again = newest([stored]).release!;
      expect('${again.version}', '1.2.0');
      expect(again.file.sha256, sha256Of([1, 2, 3]));
      // After the update it is no longer newer.
      expect(newest([stored], running: '1.2.0').release, isNull);
    });
  });

  group('what the phone remembers', () {
    final now = DateTime(2027, 4, 12, 9);
    const NewestUpdate nothing = (release: null, passedOver: null);
    final running = version('1.1.0');

    test('lets the app look once a day, and sooner after a failure', () {
      bool due(UpdateMemory memory, Duration later) =>
          memory.isLookDue(now.add(later));
      expect(const UpdateMemory().isLookDue(now), isTrue);

      final looked = const UpdateMemory().looked(
        now,
        nothing,
        running: running,
      );
      expect(due(looked, const Duration(hours: 23, minutes: 59)), isFalse);
      expect(due(looked, const Duration(hours: 24)), isTrue);

      final failed = looked.trying(now.add(const Duration(hours: 24)));
      expect(due(failed, const Duration(hours: 27)), isFalse);
      expect(due(failed, const Duration(hours: 28)), isTrue);
    });

    test('is not misled by a clock that was set back', () {
      final looked = const UpdateMemory().looked(
        DateTime(2031),
        nothing,
        running: running,
      );
      expect(looked.isLookDue(now), isTrue);
      final (v, later) = (version('1.2.0'), DateTime(2031));
      expect(const UpdateMemory().notNow(v, later).mayOffer(v, now), isTrue);
    });

    test('hides one version for a week or for good', () {
      final (v, next) = (version('1.2.0'), version('1.3.0'));
      final later = const UpdateMemory().notNow(v, now);
      expect(later.mayOffer(v, now.add(const Duration(days: 6))), isFalse);
      expect(later.mayOffer(v, now.add(const Duration(days: 7))), isTrue);
      expect(later.mayOffer(next, now), isTrue);

      final skipped = const UpdateMemory().skipping(v);
      expect(skipped.mayOffer(v, DateTime(2040)), isFalse);
      expect(skipped.mayOffer(next, now), isTrue);
    });

    test('knows once what the version has brought that is running now', () {
      final (v, next) = (version('1.2.0'), version('1.3.0'));
      final found = const UpdateMemory().looked(
        now,
        newestUpdate(
          [releaseJson('1.2.0')],
          running: running,
          abis: const ['arm64-v8a'],
          source: github,
        ),
        running: running,
      );
      expect(found.notesOf(v), contains('One thing'));
      expect(found.notesOf(running), isNull);
      // Something else was installed by hand.
      expect(found.mayWelcome(next), isFalse);
      expect(const UpdateMemory().mayWelcome(v), isFalse);

      expect(found.mayWelcome(v), isTrue);
      // The first look after the update finds nothing newer.
      final looked = found.looked(now, nothing, running: v);
      expect(looked.mayWelcome(v), isTrue);
      expect(looked.welcoming(v).mayWelcome(v), isFalse);
      // It is still there for the card that is open.
      expect(looked.welcoming(v).notesOf(v), isNotNull);
      // A release that was taken back before is forgotten as ever.
      expect(found.looked(now, nothing, running: running).found, isNull);

      for (final odd in [
        {'tag_name': 'v1.2.0'},
        {'tag_name': 'v1.2.0', 'body': 5},
        {'tag_name': 'v1.2.0', 'body': ' '},
      ]) {
        expect(UpdateMemory(found: odd).mayWelcome(v), isFalse);
      }
    });

    test('survives being stored, and anything odd in there', () {
      final memory = const UpdateMemory()
          .looked(now, (
            release: null,
            passedOver: version('1.4.0'),
          ), running: running)
          .skipping(version('1.2.0'))
          .notNow(version('1.3.0'), now)
          .offering(version('1.3.0'))
          .welcoming(version('1.1.0'));
      final again = UpdateMemory.fromStored(memory.toStored());
      expect(again.toStored(), memory.toStored());
      expect(again.lookedAt, now);
      expect(again.passedOver, version('1.4.0'));
      expect(again.offered, version('1.3.0'));
      expect(again.welcomed, version('1.1.0'));
      expect(again.looked(now, nothing, running: running).passedOver, isNull);
      for (final odd in [
        null,
        5,
        'x',
        const <Object?>[],
        const {'lookedAt': 'x', 'triedAt': -1, 'skipped': 4, 'laterAt': 1.5},
        const {'lookedAt': 9000000000000000},
        const {'passedOver': 'x'},
      ]) {
        final read = UpdateMemory.fromStored(odd);
        expect(read.toStored(), isEmpty, reason: '$odd');
      }
    });
  });

  test('every code of the phone has a meaning', () {
    expect(problemOfCode('storage'), UpdateProblem.noRoom);
    expect(problemOfCode('otherKey'), UpdateProblem.wrongFile);
    expect(problemOfCode('busy'), UpdateProblem.stillInstalling);
    expect(problemOfCode('something new'), UpdateProblem.unexpected);
  });
}
