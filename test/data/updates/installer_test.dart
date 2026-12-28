import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/updates/installer.dart';

void main() {
  const channel = MethodChannel('spendlight/updates');
  const installer = PlatformUpdateInstaller();
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  final calls = <MethodCall>[];

  void answers(Object? Function(MethodCall call) answer) =>
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return answer(call);
      });

  tearDown(() {
    calls.clear();
    messenger.setMockMethodCallHandler(channel, null);
  });

  test('reads what the phone says about itself', () async {
    answers(
      (_) => {
        'abis': ['arm64-v8a', 'armeabi-v7a'],
        'installer': null,
        'package': 'io.github.mvrk33.spendlight',
        'versionCode': 2002,
        'folder': '/data/updates',
        'canInstall': false,
        'isForPlay': false,
      },
    );
    final phone = await installer.info();
    expect(phone.abis, ['arm64-v8a', 'armeabi-v7a']);
    expect(phone.installer, isNull);
    expect(phone.package, 'io.github.mvrk33.spendlight');
    expect(phone.versionCode, 2002);
    expect(phone.folder, '/data/updates');
    expect(phone.canInstall, isFalse);
    expect(phone.isForPlay, isFalse);
  });

  test('hands over the path and the checksum', () async {
    answers(
      (call) => switch (call.method) {
        'allow' => true,
        'check' => null,
        'install' => 'cancelled',
        _ => throw MissingPluginException(),
      },
    );
    expect(await installer.allow(), isTrue);
    expect(await installer.check('/a.apk'), isNull);
    expect(await installer.install('/a.apk', sha256: 'ab'), 'cancelled');
    expect(calls.map((call) => call.method), ['allow', 'check', 'install']);
    expect(calls[1].arguments, {'path': '/a.apk'});
    expect(calls[2].arguments, {'path': '/a.apk', 'sha256': 'ab'});
  });

  test('passes on a refusal', () async {
    answers((_) => 'otherKey');
    expect(await installer.check('/a.apk'), 'otherKey');
  });
}
