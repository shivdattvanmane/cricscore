/// CricScore Production — Application Entry Point
/// Initializes Firebase, validates environment config, and runs the app.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:cricscore/core/config/app_config.dart';
import 'package:cricscore/core/config/firebase_options.dart';
import 'package:cricscore/core/constants/app_theme.dart';
import 'package:cricscore/features/splash/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize environment configuration
  final envResult = await AppConfig.init();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Authenticate user anonymously for match creation & spectator sync
  try {
    if (FirebaseAuth.instance.currentUser == null) {
      await FirebaseAuth.instance.signInAnonymously();
    }
  } catch (e) {
    debugPrint('Anonymous auth on init: $e');
  }

  runApp(
    CricScoreApp(
      envValid: envResult.isValid,
      envError: envResult.errorMessage,
    ),
  );
}

/// Root app widget — handles environment validation and routing
class CricScoreApp extends StatelessWidget {
  final bool envValid;
  final String? envError;

  const CricScoreApp({
    super.key,
    required this.envValid,
    this.envError,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      // If env is not valid, show setup screen; otherwise show splash
      home: envValid ? const SplashScreen() : _EnvSetupScreen(envError: envError),
    );
  }
}

/// Environment setup screen — shown when .env is missing or misconfigured
class _EnvSetupScreen extends StatelessWidget {
  final String? envError;

  const _EnvSetupScreen({this.envError});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.lg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.error_outline,
                  size: 64,
                  color: AppColors.error,
                ),
              ),
              const SizedBox(height: AppDimensions.lg),
              Text(
                'Configuration Missing',
                style: AppTextStyles.headlineSmall.copyWith(
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimensions.md),
              Text(
                envError ?? 'Please configure your .env file with required API keys and Firebase credentials.',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimensions.xl),
              Text(
                'Copy .env.example to .env and fill in your credentials.',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
