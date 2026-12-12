// ignore_for_file: non_constant_identifier_names

/// CricScore Production — Core Constants & Design Tokens
/// Light-only modern cricket design system

import 'package:flutter/material.dart';

/// ── App Metadata ──────────────────────────────────────────────────────────
class AppConstants {
  static const String appName = 'CricScore';
  static const String packageName = 'cricscore';
  static const String version = '2.0.0';
  static const String buildNumber = '1';

  /// Firestore collection for live matches
  static const String matchesCollection = 'matches';

  /// Max players per team
  static const int maxPlayersPerTeam = 11;

  /// Available over formats
  static const List<int> availableOvers = [2, 5, 10, 20, 50];

  /// Match code length
  static const int matchCodeLength = 6;

  /// Recent balls to display
  static const int recentBallsDisplayLimit = 12;

  /// Commentary entries to display
  static const int commentaryDisplayLimit = 10;
}

/// ── Colors (Light Theme Only) ─────────────────────────────────────────────
class AppColors {
  // ── Primary Cricket Palette ──
  static const Color cricketGreenDark = Color(0xFF1B5E20);     // Deep forest green
  static const Color cricketGreen = Color(0xFF2E7D32);         // Cricket ground green
  static const Color cricketGreenLight = Color(0xFF66BB6A);    // Soft accent green
  static const Color cricketGreenExtraLight = Color(0xFFC8E6C9);

  // ── Backgrounds & Surfaces ──
  static const Color background = Color(0xFFFAFBF9);           // Off-white pitch
  static const Color surface = Color(0xFFFFFFFF);              // Pure white
  static const Color surfaceVariant = Color(0xFFF1F5F1);       // Slightly tinted
  static const Color surfaceContainer = Color(0xFFE8F0E8);     // Container tint

  // ── Text ──
  static const Color textPrimary = Color(0xFF1A2E1A);          // Dark forest
  static const Color textSecondary = Color(0xFF6B7B6B);        // Muted green-grey
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnSecondary = Color(0xFFFFFFFF);
  static const Color textInverse = Color(0xFF1A2E1A);

  // ── Accents ──
  static const Color accentGold = Color(0xFFD9A441);           // Trophy gold
  static const Color accentGoldLight = Color(0xFFF3E3C3);
  static const Color liveRed = Color(0xFFD32F2F);              // Live match red
  static const Color liveRedLight = Color(0xFFFFEBEE);

  // ── Borders & Dividers ──
  static const Color borderLight = Color(0xFFE3EBE4);
  static const Color borderMedium = Color(0xFFC9D6C9);
  static const Color divider = Color(0xFFEEF3EE);

  // ── Status Colors ──
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFF9A825);
  static const Color error = Color(0xFFD32F2F);
  static const Color info = Color(0xFF1976D2);

  // ── Shadow Colors ──
  static const Color shadowLight = Color(0x0F000000);
  static const Color shadowMedium = Color(0x1A000000);
}

/// ── Typography ────────────────────────────────────────────────────────────
class AppTextStyles {
  static const TextStyle displayLarge = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
    height: 1.1,
  );

  static const TextStyle displayMedium = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.3,
    height: 1.15,
  );

  static const TextStyle headlineLarge = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.2,
    height: 1.2,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.1,
    height: 1.25,
  );

  static const TextStyle headlineSmall = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: 0,
    height: 1.3,
  );

  static const TextStyle titleLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: 0.1,
    height: 1.35,
  );

  static const TextStyle titleMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: 0.1,
    height: 1.4,
  );

  static const TextStyle titleSmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: 0.1,
    height: 1.4,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.5,
  );

  static const TextStyle labelLarge = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: 0.1,
  );

  static const TextStyle labelMedium = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    letterSpacing: 0.1,
  );

  static const TextStyle labelSmall = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    letterSpacing: 0.1,
  );

  static const TextStyle scoreLarge = TextStyle(
    fontSize: 56,
    fontWeight: FontWeight.w900,
    color: AppColors.cricketGreenDark,
    letterSpacing: -2,
    height: 1,
  );

  static const TextStyle scoreMedium = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    color: AppColors.cricketGreenDark,
    letterSpacing: -1,
    height: 1,
  );

  static const TextStyle scoreSmall = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.cricketGreenDark,
    height: 1,
  );
}

/// ── Dimensions ────────────────────────────────────────────────────────────
class AppDimensions {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;

  static const BorderRadius radiusSm = BorderRadius.all(Radius.circular(8));
  static const BorderRadius radiusMd = BorderRadius.all(Radius.circular(12));
  static const BorderRadius radiusLg = BorderRadius.all(Radius.circular(16));
  static const BorderRadius radiusXl = BorderRadius.all(Radius.circular(20));
  static const BorderRadius radiusFull = BorderRadius.all(Radius.circular(28));

  static const double cardElevation = 0;
  static const double cardShadowBlur = 10;
  static const double cardShadowSpread = 1;
}

/// ── Assets ────────────────────────────────────────────────────────────────
class AppAssets {
  static const String images = 'assets/images';
  static const String logo = '$images/applogo.png';
  static const String splashLogo = '$images/cricscore.png';
  static const String backgroundImg = '$images/background.jpg';
  static const String loginImg = '$images/login.jpg';
  static const String signupImg = '$images/signup.jpg';

  /// Icons (using Material Icons — no external asset needed)
}

/// ── Theme Data ────────────────────────────────────────────────────────────
class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.cricketGreen,
        onPrimary: AppColors.textOnPrimary,
        secondary: AppColors.cricketGreenLight,
        onSecondary: AppColors.textOnSecondary,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        error: AppColors.error,
        onError: AppColors.textOnPrimary,
        inversePrimary: AppColors.cricketGreenDark,
        outline: AppColors.borderMedium,
        outlineVariant: AppColors.borderLight,
        shadow: AppColors.shadowLight,
        inverseSurface: AppColors.textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        titleTextStyle: AppTextStyles.headlineSmall,
        iconTheme: IconThemeData(color: AppColors.cricketGreen),
        scrolledUnderElevation: 0,
      ),
      cardTheme: const CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppDimensions.radiusLg,
          side: BorderSide(color: AppColors.borderLight, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.cricketGreen,
          foregroundColor: AppColors.textOnPrimary,
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: AppDimensions.radiusMd,
          ),
          textStyle: AppTextStyles.labelLarge,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.cricketGreen,
          foregroundColor: AppColors.textOnPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: AppDimensions.radiusMd,
          ),
          textStyle: AppTextStyles.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.cricketGreen,
          side: const BorderSide(color: AppColors.cricketGreen, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: AppDimensions.radiusMd,
          ),
          textStyle: AppTextStyles.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.cricketGreen,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          textStyle: AppTextStyles.labelMedium,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceVariant,
        hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
        labelStyle: AppTextStyles.labelLarge.copyWith(color: AppColors.textSecondary),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: AppDimensions.radiusMd,
          borderSide: const BorderSide(color: AppColors.borderMedium, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppDimensions.radiusMd,
          borderSide: const BorderSide(color: AppColors.borderMedium, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppDimensions.radiusMd,
          borderSide: const BorderSide(color: AppColors.cricketGreen, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppDimensions.radiusMd,
          borderSide: const BorderSide(color: AppColors.error, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppDimensions.radiusMd,
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.cricketGreen,
        unselectedItemColor: AppColors.textSecondary,
        selectedLabelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
        unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
        elevation: 4,
        type: BottomNavigationBarType.fixed,
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: AppColors.cricketGreen,
        unselectedLabelColor: AppColors.textSecondary,
        indicatorColor: AppColors.cricketGreen,
        indicatorSize: TabBarIndicatorSize.tab,
        labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.cricketGreen;
          }
          return AppColors.surface;
        }),
        checkColor: WidgetStateProperty.all(AppColors.textOnPrimary),
        side: const BorderSide(color: AppColors.borderMedium),
        shape: RoundedRectangleBorder(borderRadius: AppDimensions.radiusSm),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.cricketGreen;
          }
          return AppColors.textSecondary;
        }),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.cricketGreen;
          }
          return AppColors.borderMedium;
        }),
        trackColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.cricketGreenExtraLight;
          }
          return AppColors.borderLight;
        }),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.cricketGreen,
        circularTrackColor: AppColors.borderLight,
      ),
      tooltipTheme: const TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.textPrimary,
          borderRadius: AppDimensions.radiusSm,
        ),
        textStyle: AppTextStyles.bodySmall,
      ),
      textSelectionTheme: const TextSelectionThemeData(
        selectionColor: AppColors.cricketGreenExtraLight,
        selectionHandleColor: AppColors.cricketGreen,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
          TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
        },
      ),
    );
  }

  /// Shared card shadow
  static BoxShadow get cardShadow => BoxShadow(
        color: AppColors.shadowLight,
        blurRadius: AppDimensions.cardShadowBlur,
        offset: const Offset(0, 4),
        spreadRadius: AppDimensions.cardShadowSpread,
      );

  /// Active card shadow (slightly darker)
  static BoxShadow get activeCardShadow => BoxShadow(
        color: AppColors.shadowMedium.withValues(alpha: 0.6),
        blurRadius: 14,
        offset: const Offset(0, 6),
        spreadRadius: 1,
      );
}
