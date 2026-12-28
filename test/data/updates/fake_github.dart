import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/dart.dart';
import 'package:flutter_test/flutter_test.dart';

String sha256Of(List<int> bytes) => [
  for (final byte in const DartSha256().hashSync(bytes).bytes)
    byte.toRadixString(16).padLeft(2, '0'),
].join();

/// Bytes that stand for an app.
Uint8List someApp([int size = 200000]) =>
    Uint8List.fromList([for (var i = 0; i < size; i++) i * 7 % 251]);

/// One release in the words of GitHub. [change] is for what should be odd.
Map<String, Object?> releaseJson(
  String version, {
  List<int>? app,
  List<String> kinds = const ['arm64', 'older-phones', 'emulator'],
  void Function(Map<String, Object?> release)? change,
  void Function(Map<String, Object?> asset)? changeAsset,
}) {
  final bytes = app ?? const [1, 2, 3];
  final release = <String, Object?>{
    'tag_name': 'v$version',
    'draft': false,
    'prerelease': false,
    'body': '## New in $version\r\n- One thing',
    'assets': [
      for (final name in [
        'SHA256SUMS.txt',
        for (final kind in kinds) 'spendlight-$version-$kind.apk',
      ])
        <String, Object?>{
          'name': name,
          'size': bytes.length,
          'digest': 'sha256:${sha256Of(bytes)}',
          'browser_download_url':
              'https://github.com/mvrk33/spendlight/releases/download/v$version/$name',
        },
    ],
  };
  for (final asset in release['assets']! as List) {
    changeAsset?.call(asset as Map<String, Object?>);
  }
  change?.call(release);
  return release;
}

/// A connection that must never be opened. The test fails even when the app
/// catches what is thrown here.
HttpClient noConnection() {
  final failure = TestFailure('Something was asked of the internet');
  Zone.current.handleUncaughtError(failure, StackTrace.current);
  throw failure;
}

/// Answers for every address on this computer, so that the app can ask the real
/// ones and its rules for them stay as they are.
class FakeGitHub {
  FakeGitHub._(this._server) {
    _server.listen((request) async {
      final host = request.headers.host ?? '';
      seen.add('$host${request.uri}');
      headers.add({
        for (final name in _namesOf(request.headers))
          name: request.headers.value(name)!,
      });
      try {
        final from = '$host${request.uri}' == list ? list : host;
        await (answers[from] ?? _notFound)(request);
      } on Object catch (_) {
        // The app has hung up.
      }
    });
  }

  static Future<FakeGitHub> start() async =>
      FakeGitHub._(await HttpServer.bind(InternetAddress.loopbackIPv4, 0));

  final HttpServer _server;

  /// Every address that a connection was opened to, also if nothing was sent.
  final connected = <Uri>[];

  /// Every request, as host and path.
  final seen = <String>[];
  final headers = <Map<String, String>>[];

  /// By host, and one for [list].
  final answers = <String, FutureOr<void> Function(HttpRequest request)>{};

  /// Never connects at all.
  var isUnreachable = false;

  /// Asked first. Nobody has it unless a test says so.
  static const list =
      'github.com/mvrk33/spendlight/releases/download/updates/updates.json';
  static const api = 'api.github.com';
  static const site = 'github.com';
  static const files = 'release-assets.githubusercontent.com';

  static Iterable<String> _namesOf(HttpHeaders headers) {
    final names = <String>[];
    headers.forEach((name, _) => names.add(name));
    return names;
  }

  HttpClient open() => HttpClient()
    ..connectionFactory = (uri, proxyHost, proxyPort) async {
      connected.add(uri);
      if (isUnreachable) throw const SocketException('No network');
      return Socket.startConnect(InternetAddress.loopbackIPv4, _server.port);
    };

  void lists(List<Object?> releases) {
    says(list, jsonEncode(releases));
    says(api, jsonEncode(releases));
  }

  void says(String host, String text, {int status = 200}) =>
      answers[host] = (request) async {
        request.response
          ..statusCode = status
          ..write(text);
        await request.response.close();
      };

  void sends(String host, String target, {int status = 302}) =>
      answers[host] = (request) async {
        request.response
          ..statusCode = status
          ..headers.set(HttpHeaders.locationHeader, target);
        await request.response.close();
      };

  /// The file, by way of the same two addresses as at the real one.
  void offers(List<int> app, {bool saysLength = true}) {
    sends(site, 'https://$files/app?signature=x');
    answers[files] = (request) async {
      if (saysLength) request.response.contentLength = app.length;
      request.response.add(app);
      await request.response.close();
    };
  }

  /// Sends [app] and then nothing more, without hanging up.
  void stopsAfter(List<int> app, {required int length}) {
    answers[site] = (request) async {
      request.response
        ..contentLength = length
        ..bufferOutput = false
        ..add(app);
      await request.response.flush();
    };
  }

  static Future<void> _notFound(HttpRequest request) async {
    request.response.statusCode = 404;
    await request.response.close();
  }

  Future<void> stop() => _server.close(force: true);
}
