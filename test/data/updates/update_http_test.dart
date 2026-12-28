import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/updates/update_download.dart';
import 'package:spendlight/data/updates/update_feed.dart';
import 'package:spendlight/data/updates/update_http.dart';
import 'package:spendlight/domain/updates.dart';

import 'fake_github.dart';

Matcher problem(UpdateProblem problem) => throwsA(
  isA<UpdateException>().having((e) => e.problem, 'problem', problem),
);

/// Asks the real addresses with the real rules. Only the wires end here.
void main() {
  late FakeGitHub github;
  late Directory folder;

  setUp(() async {
    github = await FakeGitHub.start();
    folder = await Directory.systemTemp.createTemp('spendlight_update');
  });
  tearDown(() async {
    await github.stop();
    await folder.delete(recursive: true);
  });

  const quick = (
    answer: Duration(milliseconds: 300),
    silence: Duration(milliseconds: 300),
  );
  final source = UpdateSource.of(
    package: appPackage,
    installer: null,
    isForPlay: false,
  )!;

  group('the feed', () {
    Future<Object?> read({Patience patience = quick, Cancel? cancel}) =>
        UpdateFeed(UpdateHttp(github.open, patience: patience))
            .read(source, cancel: cancel ?? Cancel());

    test('is asked for without a word about the phone or the app', () async {
      github
        ..sends(FakeGitHub.list, 'https://${FakeGitHub.files}/list?signature=x')
        ..says(FakeGitHub.files, jsonEncode([releaseJson('1.2.0')]));
      expect(await read(), hasLength(1));
      // Not the address that answers only 60 times an hour.
      expect(github.seen, [
        'github.com/mvrk33/spendlight/releases/download/updates/updates.json',
        '${FakeGitHub.files}/list?signature=x',
      ]);
      expect(github.connected.map((uri) => uri.scheme), ['https', 'https']);
      expect(github.headers, [
        {'host': 'github.com', 'user-agent': 'Spendlight'},
        {'host': FakeGitHub.files, 'user-agent': 'Spendlight'},
      ]);
    });

    test('comes from GitHub itself when there is no sound list', () async {
      Future<void> hangs(HttpRequest request) => Completer<void>().future;
      final oddities = <String, void Function()>{
        'missing': () => github.answers.remove(FakeGitHub.list),
        'too often': () => github.says(FakeGitHub.list, '', status: 429),
        'a page': () => github.says(FakeGitHub.list, '<html>'),
        'no list': () => github.says(FakeGitHub.list, '{}'),
        'empty': () => github.says(FakeGitHub.list, ''),
        'elsewhere': () => github.sends(FakeGitHub.list, 'https://example.com'),
        'silent': () => github.answers[FakeGitHub.list] = hangs,
      };
      for (final MapEntry(key: reason, value: happens) in oddities.entries) {
        github.lists([releaseJson('1.2.0')]);
        happens();
        github.seen.clear();
        expect(await read(), hasLength(1), reason: reason);
        expect(github.seen, hasLength(2), reason: reason);
        expect(github.seen.last, startsWith('api.github.com/'), reason: reason);
      }
      expect(github.connected.map((uri) => uri.host).toSet(), {
        'github.com',
        'api.github.com',
      });
    });

    test('says how it went at the last address', () async {
      github
        ..says(FakeGitHub.list, '', status: 500)
        ..says(FakeGitHub.api, '{}', status: 403);
      await expectLater(read(), problem(UpdateProblem.tooOften));
    });

    test('is asked of no other address once it was stopped', () async {
      github.answers[FakeGitHub.list] = (_) => Completer<void>().future;
      final cancel = Cancel();
      final reading = read(cancel: cancel);
      Timer(const Duration(milliseconds: 50), cancel.cancel);
      await expectLater(reading, throwsA(isA<UpdateCancelled>()));
      expect(github.connected, hasLength(1));
    });

    test('asks GitHub itself in the words it wants', () async {
      github.says(FakeGitHub.api, '[]');
      expect(await read(), isEmpty);
      expect(
        github.seen.last,
        'api.github.com/repos/mvrk33/spendlight/releases?per_page=10',
      );
      expect(github.headers.last, {
        'host': 'api.github.com',
        'accept': 'application/vnd.github+json',
        'x-github-api-version': '2022-11-28',
        'user-agent': 'Spendlight',
      });
    });

    test('keeps no cookies', () async {
      github.answers[FakeGitHub.api] = (request) async {
        request.response
          ..cookies.add(Cookie('id', 'x'))
          ..write('[]');
        await request.response.close();
      };
      final feed = UpdateFeed(UpdateHttp(github.open));
      await feed.read(source, cancel: Cancel());
      await feed.read(source, cancel: Cancel());
      expect(github.headers.last.keys, isNot(contains('cookie')));
    });

    test('may move within GitHub', () async {
      github.answers[FakeGitHub.api] = (request) async {
        final isMoved = request.uri.path == '/repositories/7/releases';
        request.response.statusCode = isMoved ? 200 : 301;
        if (isMoved) {
          request.response.write('[]');
        } else {
          request.response.headers.set('location', '/repositories/7/releases');
        }
        await request.response.close();
      };
      expect(await read(), isEmpty);
      expect(github.seen.skip(1), hasLength(2));
    });

    test('is not followed anywhere else', () async {
      for (final target in [
        'https://example.com/feed',
        'http://api.github.com/feed',
        'https://api.github.com@example.com/feed',
        '//example.com/feed',
        'file:///etc/hosts',
        'http://10.0.2.2/feed',
      ]) {
        github
          ..connected.clear()
          ..sends(FakeGitHub.api, target);
        await expectLater(
          read(),
          problem(UpdateProblem.unexpected),
          reason: target,
        );
        expect(github.connected.map((uri) => uri.host), [
          'github.com',
          'api.github.com',
        ], reason: target);
      }
    });

    test('is given up when it leads in circles', () async {
      github.sends(FakeGitHub.api, 'https://api.github.com/again');
      await expectLater(read(), problem(UpdateProblem.unexpected));
      expect(github.seen.skip(1), hasLength(6));
    });

    test('is refused when it is no JSON, or no text', () async {
      for (final text in ['', '<html>', '[{"a":', '{} {}', '{}']) {
        github.says(FakeGitHub.api, text);
        await expectLater(read(), problem(UpdateProblem.unexpected));
      }
      github.answers[FakeGitHub.api] = (request) async {
        request.response.add([0x22, 0xff, 0xfe, 0x22]);
        await request.response.close();
      };
      await expectLater(read(), problem(UpdateProblem.unexpected));
    });

    test('is refused when it is far too large', () async {
      github.says(FakeGitHub.api, '[${' ' * 1024 * 1024}]');
      await expectLater(read(), problem(UpdateProblem.unexpected));
      github.says(FakeGitHub.api, '[${' ' * (1024 * 1024 - 2)}]');
      expect(await read(), isEmpty);
    });

    test('says what GitHub said', () async {
      for (final (status, expected) in [
        (403, UpdateProblem.tooOften),
        (429, UpdateProblem.tooOften),
        (404, UpdateProblem.unexpected),
        (500, UpdateProblem.unexpected),
        (304, UpdateProblem.unexpected),
      ]) {
        github.says(FakeGitHub.api, status == 304 ? '' : '{}', status: status);
        await expectLater(read(), problem(expected), reason: '$status');
      }
    });

    test('notices when there is no network', () async {
      github.isUnreachable = true;
      await expectLater(read(), problem(UpdateProblem.offline));
    });

    test('does not wait for ever for an answer', () async {
      github.answers[FakeGitHub.api] = (_) => Completer<void>().future;
      await expectLater(read(), problem(UpdateProblem.offline));
    });

    test('does not wait for ever for the rest of one', () async {
      github.answers[FakeGitHub.api] = (request) async {
        request.response
          ..bufferOutput = false
          ..write('[');
        await request.response.flush();
      };
      await expectLater(read(), problem(UpdateProblem.offline));
    });

    test('can be stopped while waiting', () async {
      github.answers[FakeGitHub.api] = (_) => Completer<void>().future;
      final cancel = Cancel();
      final reading = read(
        patience: (
          answer: const Duration(minutes: 1),
          silence: const Duration(minutes: 1),
        ),
        cancel: cancel,
      );
      Timer(const Duration(milliseconds: 50), cancel.cancel);
      await expectLater(reading, throwsA(isA<UpdateCancelled>()));
    });

    test('is not even asked for after it was stopped', () async {
      await expectLater(
        read(cancel: Cancel()..cancel()),
        throwsA(isA<UpdateCancelled>()),
      );
      expect(github.connected, isEmpty);
    });

    test('errors name no address', () {
      expect(
        '${const UpdateException(UpdateProblem.offline)}',
        'UpdateException(offline)',
      );
    });
  });

  group('the download', () {
    final app = someApp();

    UpdateFile file({String? sha256, int? size, String? url}) => UpdateFile(
      name: 'spendlight-1.2.0-arm64.apk',
      size: size ?? app.length,
      sha256: sha256 ?? sha256Of(app),
      url: Uri.parse(url ?? 'https://github.com/x/spendlight.apk'),
    );

    Future<File> fetch(
      UpdateFile file, {
      Cancel? cancel,
      void Function(int received)? onProgress,
    }) => UpdateDownload(UpdateHttp(github.open, patience: quick)).fetch(
      file,
      source: source,
      folder: folder,
      cancel: cancel ?? Cancel(),
      onProgress: onProgress,
    );

    void expectNothingLeft() => expect(folder.listSync(), isEmpty);

    test('brings the file, by way of the addresses of GitHub', () async {
      github.offers(app);
      final steps = <int>[];
      final found = await fetch(file(), onProgress: steps.add);
      expect(await found.readAsBytes(), app);
      expect(folder.listSync(), hasLength(1));
      expect(steps.last, app.length);
      expect(steps, [...steps]..sort());
      expect(github.connected.map((uri) => uri.host), [
        FakeGitHub.site,
        FakeGitHub.files,
      ]);
      for (final headers in github.headers) {
        expect(headers.keys.toSet(), {'host', 'user-agent'});
        expect(headers['user-agent'], 'Spendlight');
      }
    });

    test('replaces what was left of another one', () async {
      github.offers(app);
      for (final name in ['update.apk', 'update.part']) {
        await File('${folder.path}/$name').writeAsBytes([1, 2, 3]);
      }
      expect(await (await fetch(file())).length(), app.length);
      expect(folder.listSync(), hasLength(1));
    });

    test('deletes a file with one wrong byte', () async {
      final changed = Uint8List.fromList(app);
      changed[app.length ~/ 2] ^= 1;
      github.offers(changed);
      await expectLater(fetch(file()), problem(UpdateProblem.wrongFile));
      expectNothingLeft();
    });

    test('deletes a file of another size', () async {
      for (final size in [app.length - 1, app.length + 1]) {
        for (final saysLength in [true, false]) {
          github.offers(app, saysLength: saysLength);
          await expectLater(
            fetch(file(size: size)),
            problem(UpdateProblem.wrongFile),
          );
          expectNothingLeft();
        }
      }
    });

    test('stops at the size that was promised', () async {
      github
        ..sends(FakeGitHub.site, 'https://${FakeGitHub.files}/app')
        ..answers[FakeGitHub.files] = (request) async {
          for (var i = 0; i < 20; i++) {
            request.response.add(app);
            await request.response.flush();
            await Future<void>.delayed(const Duration(milliseconds: 1));
          }
          await request.response.close();
        };
      var most = 0;
      await expectLater(
        fetch(file(), onProgress: (received) => most = received),
        problem(UpdateProblem.wrongFile),
      );
      expect(most, lessThanOrEqualTo(app.length));
      expectNothingLeft();
    });

    test('is not followed to another host or to http', () async {
      for (final target in [
        'https://example.com/app',
        'http://${FakeGitHub.files}/app',
      ]) {
        github
          ..connected.clear()
          ..sends(FakeGitHub.site, target);
        await expectLater(fetch(file()), problem(UpdateProblem.unexpected));
        expect(github.connected, hasLength(1), reason: target);
        expectNothingLeft();
      }
    });

    test('never starts at another host or over http', () async {
      for (final url in ['https://example.com/a', 'http://github.com/a']) {
        await expectLater(
          fetch(file(url: url)),
          problem(UpdateProblem.unexpected),
        );
      }
      expect(github.connected, isEmpty);
    });

    test('leaves nothing when the connection breaks off', () async {
      github.answers[FakeGitHub.site] = (request) async {
        final socket = await request.response.detachSocket(writeHeaders: false);
        socket.write(
          'HTTP/1.1 200 OK\r\ncontent-length: ${app.length}\r\n\r\n',
        );
        socket.add(Uint8List.sublistView(app, 0, 1000));
        await socket.flush();
        socket.destroy();
      };
      await expectLater(fetch(file()), problem(UpdateProblem.offline));
      expectNothingLeft();
    });

    test('leaves nothing when the server goes quiet', () async {
      github.stopsAfter(
        Uint8List.sublistView(app, 0, 1000),
        length: app.length,
      );
      await expectLater(fetch(file()), problem(UpdateProblem.offline));
      expectNothingLeft();
    });

    test('can be stopped halfway and leaves nothing', () async {
      github.stopsAfter(
        Uint8List.sublistView(app, 0, 1000),
        length: app.length,
      );
      final cancel = Cancel();
      await expectLater(
        fetch(file(), cancel: cancel, onProgress: (_) => cancel.cancel()),
        throwsA(isA<UpdateCancelled>()),
      );
      expectNothingLeft();
    });

    test('says when the phone cannot keep the file', () async {
      github.offers(app);
      final missing = Directory('${folder.path}/gone');
      await expectLater(
        UpdateDownload(UpdateHttp(github.open))
            .fetch(file(), source: source, folder: missing, cancel: Cancel()),
        problem(UpdateProblem.noRoom),
      );
    });

    test('deletes only its own files', () async {
      final other = File('${folder.path}/finance.db');
      await other.writeAsString('x');
      await File('${folder.path}/update.apk').writeAsString('x');
      await UpdateDownload(UpdateHttp(noConnection)).clear(folder);
      expect(folder.listSync().single.path, endsWith('finance.db'));
    });
  });
}
