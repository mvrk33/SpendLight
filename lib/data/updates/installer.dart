import 'package:flutter/services.dart';

/// What the phone says about itself and this copy of the app.
final class UpdatePhone {
  const UpdatePhone({
    required this.abis,
    required this.installer,
    required this.package,
    required this.versionCode,
    required this.folder,
    required this.canInstall,
    required this.isForPlay,
  });

  /// The kinds of apps it runs, the best one first.
  final List<String> abis;

  /// The app that installed this one, if that is known.
  final String? installer;
  final String package;
  final int versionCode;

  /// Where downloads go. No other app can read it, and no backup has it.
  final String folder;

  /// Whether the user lets this app install others.
  final bool canInstall;

  /// Built for Google Play, without the permission to install.
  final bool isForPlay;
}

/// Hands an update to Android, which asks the user before it installs anything.
abstract interface class UpdateInstaller {
  Future<UpdatePhone> info();

  /// Opens the page of the phone's settings where this app may be allowed to
  /// install. Says whether it is, once the user is back.
  Future<bool> allow();

  /// Null when the file at [path] is a newer version of this very app, signed
  /// with the same key. Otherwise a code.
  Future<String?> check(String path);

  /// Checks everything again and installs exactly the bytes that belong to
  /// [sha256]. Answers with a code when it did not happen. When it did, the app
  /// is replaced, and nobody is left to answer to.
  Future<String> install(String path, {required String sha256});
}

class PlatformUpdateInstaller implements UpdateInstaller {
  const PlatformUpdateInstaller();

  static const _channel = MethodChannel('spendlight/updates');

  @override
  Future<UpdatePhone> info() async {
    final reply = (await _channel.invokeMapMethod<String, Object?>('info'))!;
    return UpdatePhone(
      abis: (reply['abis']! as List).cast<String>(),
      installer: reply['installer'] as String?,
      package: reply['package']! as String,
      versionCode: reply['versionCode']! as int,
      folder: reply['folder']! as String,
      canInstall: reply['canInstall']! as bool,
      isForPlay: reply['isForPlay']! as bool,
    );
  }

  @override
  Future<bool> allow() async =>
      await _channel.invokeMethod<bool>('allow') ?? false;

  @override
  Future<String?> check(String path) =>
      _channel.invokeMethod<String>('check', {'path': path});

  @override
  Future<String> install(String path, {required String sha256}) async =>
      await _channel.invokeMethod<String>('install', {
        'path': path,
        'sha256': sha256,
      }) ??
      '';
}
