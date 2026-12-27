import 'dart:io';

import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'cloud_api.dart';
import 'cloud_config.dart';

/// Google's own page for choosing an account.
abstract interface class GoogleAccount {
  /// Proof of who the user is, for signing in to the backup. Null when nobody
  /// was chosen.
  Future<String?> choose();

  /// The page asks again next time. Other phones stay signed in.
  Future<void> forget();
}

class PlatformGoogleAccount implements GoogleAccount {
  PlatformGoogleAccount(this._config);

  final CloudConfig _config;
  Future<void>? _start;

  /// Only once, and not before somebody wants a backup.
  Future<void> _started() => _start ??= () async {
    try {
      final clientId = Platform.isIOS ? _config.iosClientId : null;
      if (clientId != null) {
        // Without it in the app's own list, Google's library ends the app.
        final isReady = await const MethodChannel('spendlight/device')
            .invokeMethod<bool>(
              'hasUrlScheme',
              clientId.split('.').reversed.join('.'),
            );
        if (isReady != true) throw const CloudException(CloudProblem.refused);
      }
      await GoogleSignIn.instance.initialize(
        clientId: clientId,
        serverClientId: _config.webClientId,
      );
    } on Object {
      _start = null;
      rethrow;
    }
  }();

  @override
  Future<String?> choose() async {
    try {
      await _started();
      final account = await GoogleSignIn.instance.authenticate();
      return account.authentication.idToken;
    } on GoogleSignInException catch (e) {
      // Android also says "canceled" when this app is not registered.
      if (e.code == GoogleSignInExceptionCode.canceled ||
          e.code == GoogleSignInExceptionCode.interrupted) {
        return null;
      }
      throw CloudException(
        e.code == GoogleSignInExceptionCode.clientConfigurationError
            ? CloudProblem.refused
            // Also when the phone has no Google account.
            : CloudProblem.noSignIn,
      );
    }
  }

  @override
  Future<void> forget() async {
    try {
      await _started();
      // Not disconnect(), which would also take away other phones' access.
      await GoogleSignIn.instance.signOut();
    } on Object catch (_) {
      // Only what the page suggests next time depends on it.
    }
  }
}
