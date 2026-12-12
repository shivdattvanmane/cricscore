/// CricScore Production — Error Widgets
/// Consistent error states across the app.

import 'package:flutter/material.dart';
import 'package:cricscore/core/constants/app_theme.dart';
import 'package:cricscore/core/widgets/custom_button.dart';

/// Full page error state
class AppError extends StatelessWidget {
  final String message;
  final String? subMessage;
  final VoidCallback? onRetry;
  final IconData icon;
  final Color? iconColor;

  const AppError({
    super.key,
    required this.message,
    this.subMessage,
    this.onRetry,
    this.icon = Icons.error_outline,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 64,
                color: iconColor ?? AppColors.error,
              ),
            ),
            const SizedBox(height: AppDimensions.lg),
            Text(
              message,
              style: AppTextStyles.headlineSmall.copyWith(
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            if (subMessage != null) ...[
              const SizedBox(height: AppDimensions.sm),
              Text(
                subMessage!,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: AppDimensions.xl),
              PrimaryButton(
                text: 'Try Again',
                onPressed: onRetry!,
                icon: Icons.refresh,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Inline error message (for form fields, list items, etc.)
class AppInlineError extends StatelessWidget {
  final String message;
  final Color? color;

  const AppInlineError({super.key, required this.message, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.md),
      child: Text(
        message,
        style: AppTextStyles.bodySmall.copyWith(
          color: color ?? AppColors.error,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

/// Network error with specific messaging
class AppNetworkError extends StatelessWidget {
  final VoidCallback? onRetry;

  const AppNetworkError({super.key, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return AppError(
      message: 'No Internet Connection',
      subMessage: 'Please check your connection and try again',
      icon: Icons.wifi_off,
      onRetry: onRetry,
    );
  }
}

/// Generic error with retry
class AppGenericError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const AppGenericError({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return AppError(
      message: message,
      icon: Icons.error_outline,
      onRetry: onRetry,
    );
  }
}
