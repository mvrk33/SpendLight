import 'dart:async';

import 'package:spendlight/data/updates/installer.dart';
import 'package:spendlight/domain/updates.dart';

/// A phone whose answers can be chosen.
class FakeInstaller implements UpdateInstaller {
  FakeInstaller(this.folder);

  final String folder;
  List<String> abis = ['arm64-v8a', 'armeabi-v7a', 'armeabi'];
  String? installer;
  String package = appPackage;
  bool isForPlay = false;
  bool canInstall = true;

  /// What the user does on the page of the phone's settings.
  bool allows = true;
  String? checkCode;
  String installCode = 'cancelled';

  /// Fails with this, as when the channel does.
  Object? error;

  /// Run while Android's own question is on the screen.
  Future<void> Function()? whileInstalling;

  /// Holds the answer to `check` back until it is done.
  Completer<void>? checking;

  final calls = <String>[];

  @override
  Future<UpdatePhone> info() async {
    calls.add('info');
    return UpdatePhone(
      abis: abis,
      installer: installer,
      package: package,
      versionCode: 2002,
      folder: folder,
      canInstall: canInstall,
      isForPlay: isForPlay,
    );
  }

  @override
  Future<bool> allow() async {
    calls.add('allow');
    return canInstall = allows;
  }

  @override
  Future<String?> check(String path) async {
    calls.add('check');
    await checking?.future;
    if (error case final error?) throw error;
    return checkCode;
  }

  @override
  Future<String> install(String path, {required String sha256}) async {
    calls.add('install $sha256');
    await whileInstalling?.call();
    return installCode;
  }
}
