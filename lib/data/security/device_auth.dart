import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';

enum DeviceAuthResult {
  success,

  /// The user closed the prompt, or it timed out.
  cancelled,

  /// Too many wrong fingerprints or faces.
  lockedOut,

  /// Nothing to check with, or the phone reported a fault.
  unavailable,
}

/// What Android writes around the reason. iOS has words of its own.
typedef DeviceAuthWords = ({String title, String hint, String cancel});

/// The phone's own fingerprint, face and screen lock.
abstract interface class DeviceAuth {
  /// Whether a fingerprint or face is set up.
  Future<bool> hasBiometrics();

  /// Whether the phone itself has any lock.
  Future<bool> hasScreenLock();

  /// With [biometricOnly] false, the phone's PIN, pattern or password also
  /// counts.
  Future<DeviceAuthResult> ask(
    String reason, {
    required bool biometricOnly,
    required DeviceAuthWords words,
  });
}

class PlatformDeviceAuth implements DeviceAuth {
  PlatformDeviceAuth();

  final _auth = LocalAuthentication();

  @override
  Future<bool> hasBiometrics() async {
    try {
      return (await _auth.getAvailableBiometrics()).isNotEmpty;
    } on Object {
      return false;
    }
  }

  @override
  Future<bool> hasScreenLock() async {
    try {
      return await _auth.isDeviceSupported();
    } on Object {
      return false;
    }
  }

  @override
  Future<DeviceAuthResult> ask(
    String reason, {
    required bool biometricOnly,
    required DeviceAuthWords words,
  }) async {
    try {
      final passed = await _auth.authenticate(
        localizedReason: reason,
        authMessages: [
          AndroidAuthMessages(
            signInTitle: words.title,
            signInHint: words.hint,
            cancelButton: words.cancel,
          ),
        ],
        biometricOnly: biometricOnly,
        persistAcrossBackgrounding: true,
      );
      return passed ? DeviceAuthResult.success : DeviceAuthResult.cancelled;
    } on LocalAuthException catch (e) {
      return switch (e.code) {
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled ||
        LocalAuthExceptionCode.timeout ||
        LocalAuthExceptionCode.authInProgress ||
        LocalAuthExceptionCode.userRequestedFallback =>
          DeviceAuthResult.cancelled,
        LocalAuthExceptionCode.temporaryLockout ||
        LocalAuthExceptionCode.biometricLockout => DeviceAuthResult.lockedOut,
        _ => DeviceAuthResult.unavailable,
      };
    } on Object {
      return DeviceAuthResult.unavailable;
    }
  }
}
