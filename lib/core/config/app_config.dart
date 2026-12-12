// ignore_for_file: non_constant_identifier_names

/// CricScore Production — Environment Configuration
/// Validates and loads .env with clear error reporting.

import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Result of environment validation
class EnvValidationResult {
  final bool isValid;
  final List<String> missingKeys;
  final String? errorMessage;

  const EnvValidationResult({
    required this.isValid,
    this.missingKeys = const [],
    this.errorMessage,
  });

  factory EnvValidationResult.success() =>
      const EnvValidationResult(isValid: true);

  factory EnvValidationResult.failure({
    required List<String> missingKeys,
    String? errorMessage,
  }) =>
      EnvValidationResult(
        isValid: false,
        missingKeys: missingKeys,
        errorMessage: errorMessage,
      );
}

class AppConfig {
  static bool _isLoaded = false;
  static EnvValidationResult? _validationResult;

  /// Required environment variables (must be present for app to function)
  static const List<String> _requiredKeys = [
    'CRICAPI_MATCH_KEY',
    'CRICAPI_SERIES_KEY',
    'FIREBASE_PROJECT_ID',
    'FIREBASE_SENDER_ID',
    'FIREBASE_STORAGE_BUCKET',
  ];

  /// Load environment variables from `.env` file and validate.
  static Future<EnvValidationResult> init() async {
    if (_isLoaded && _validationResult != null) {
      return _validationResult!;
    }

    try {
      await dotenv.load(fileName: ".env");
      _isLoaded = true;

      final missingKeys = <String>[];
      for (final key in _requiredKeys) {
        final value = dotenv.env[key];
        if (value == null || value.isEmpty || value.contains('your_')) {
          missingKeys.add(key);
        }
      }

      _validationResult = missingKeys.isEmpty
          ? EnvValidationResult.success()
          : EnvValidationResult.failure(
              missingKeys: missingKeys,
              errorMessage: 'Missing or placeholder environment variables: ${missingKeys.join(', ')}',
            );

      return _validationResult!;
    } catch (e) {
      _isLoaded = true;
      _validationResult = EnvValidationResult.failure(
        missingKeys: _requiredKeys,
        errorMessage: 'Failed to load .env file: $e',
      );
      return _validationResult!;
    }
  }

  /// Whether environment is validly configured
  static bool get isEnvValid => _validationResult?.isValid ?? false;

  /// Validation result (call init() first)
  static EnvValidationResult? get validationResult => _validationResult;

  // ── CricAPI Keys ───────────────────────────────────────────────────────
  static String get cricApiMatchKey =>
      dotenv.maybeGet('CRICAPI_MATCH_KEY') ?? '';

  static String get cricApiSeriesKey =>
      dotenv.maybeGet('CRICAPI_SERIES_KEY') ?? '';

  // ── Firebase Project & Senders ─────────────────────────────────────────
  static String get firebaseProjectId =>
      dotenv.maybeGet('FIREBASE_PROJECT_ID') ?? '';

  static String get firebaseSenderId =>
      dotenv.maybeGet('FIREBASE_SENDER_ID') ?? '';

  static String get firebaseStorageBucket =>
      dotenv.maybeGet('FIREBASE_STORAGE_BUCKET') ?? '';

  // ── Firebase Web ───────────────────────────────────────────────────────
  static String get firebaseWebApiKey =>
      dotenv.maybeGet('FIREBASE_WEB_API_KEY') ?? '';

  static String get firebaseWebAppId =>
      dotenv.maybeGet('FIREBASE_WEB_APP_ID') ?? '';

  static String get firebaseWebMeasurementId =>
      dotenv.maybeGet('FIREBASE_WEB_MEASUREMENT_ID') ?? '';

  // ── Firebase Android ───────────────────────────────────────────────────
  static String get firebaseAndroidApiKey =>
      dotenv.maybeGet('FIREBASE_ANDROID_API_KEY') ?? '';

  static String get firebaseAndroidAppId =>
      dotenv.maybeGet('FIREBASE_ANDROID_APP_ID') ?? '';

  // ── Firebase iOS ───────────────────────────────────────────────────────
  static String get firebaseIosApiKey =>
      dotenv.maybeGet('FIREBASE_IOS_API_KEY') ?? '';

  static String get firebaseIosAppId =>
      dotenv.maybeGet('FIREBASE_IOS_APP_ID') ?? '';

  static String get firebaseIosBundleId =>
      dotenv.maybeGet('FIREBASE_IOS_BUNDLE_ID') ?? 'com.cricscore.app';

  // ── Firebase Windows ───────────────────────────────────────────────────
  static String get firebaseWindowsApiKey =>
      dotenv.maybeGet('FIREBASE_WINDOWS_API_KEY') ?? '';

  static String get firebaseWindowsAppId =>
      dotenv.maybeGet('FIREBASE_WINDOWS_APP_ID') ?? '';

  static String get firebaseWindowsMeasurementId =>
      dotenv.maybeGet('FIREBASE_WINDOWS_MEASUREMENT_ID') ?? '';
}
