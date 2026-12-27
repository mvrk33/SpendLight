import 'dart:io';

/// Where backups go. Given at build time, so that nobody who copies the code
/// uses this project's cloud by accident. None of it is secret: what protects
/// the data is its encryption and the rules in `firebase/firestore.rules`.
final class CloudConfig {
  const CloudConfig({
    required this.projectId,
    required this.apiKey,
    required this.webClientId,
    this.iosClientId,
    this.auth = 'https://identitytoolkit.googleapis.com',
    this.token = 'https://securetoken.googleapis.com',
    this.firestore = 'https://firestore.googleapis.com',
  });

  /// Null when this build has no cloud. Nothing may then be asked of Google.
  static CloudConfig? fromBuild() {
    const config = CloudConfig(
      projectId: String.fromEnvironment('BACKUP_PROJECT_ID'),
      apiKey: String.fromEnvironment('BACKUP_API_KEY'),
      webClientId: String.fromEnvironment('BACKUP_WEB_CLIENT_ID'),
      iosClientId: String.fromEnvironment('BACKUP_IOS_CLIENT_ID'),
    );
    final isComplete =
        config.projectId.isNotEmpty &&
        config.apiKey.isNotEmpty &&
        config.webClientId.isNotEmpty &&
        (!Platform.isIOS || (config.iosClientId ?? '').isNotEmpty);
    return isComplete ? config : null;
  }

  final String projectId;
  final String apiKey;
  final String webClientId;
  final String? iosClientId;

  /// The services. Only tests use others.
  final String auth;
  final String token;
  final String firestore;
}
