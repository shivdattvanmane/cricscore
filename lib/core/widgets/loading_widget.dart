/// CricScore Production — Loading Widgets
/// Consistent loading states across the app.

import 'package:flutter/material.dart';
import 'package:cricscore/core/constants/app_theme.dart';

/// Full page loading indicator
class AppLoading extends StatelessWidget {
  final String? message;
  final Color? color;

  const AppLoading({super.key, this.message, this.color});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: color ?? AppColors.cricketGreen,
            strokeWidth: 3,
          ),
          if (message != null) ...[
            const SizedBox(height: AppDimensions.md),
            Text(
              message!,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

/// Page-level loading with background scaffold
class AppLoadingPage extends StatelessWidget {
  final String? message;

  const AppLoadingPage({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.borderLight,
                  width: 1,
                ),
                boxShadow: [AppTheme.cardShadow],
              ),
              child: CircularProgressIndicator(
                color: AppColors.cricketGreen,
                strokeWidth: 3,
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: AppDimensions.lg),
              Text(
                message!,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Inline loading (for buttons, list items, etc.)
class AppInlineLoading extends StatelessWidget {
  final double size;
  final Color? color;

  const AppInlineLoading({super.key, this.size = 20, this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size,
      width: size,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        valueColor: AlwaysStoppedAnimation<Color>(
          color ?? AppColors.cricketGreen,
        ),
      ),
    );
  }
}
