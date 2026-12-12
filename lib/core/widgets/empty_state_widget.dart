/// CricScore Production — Empty State Widgets
/// Consistent empty states across the app.

import 'package:flutter/material.dart';
import 'package:cricscore/core/constants/app_theme.dart';
import 'package:cricscore/core/widgets/custom_button.dart';

/// Empty state with icon, title, subtitle, and optional action
class AppEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;
  final Color? iconColor;

  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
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
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 64,
                color: iconColor ?? AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppDimensions.lg),
            Text(
              title,
              style: AppTextStyles.headlineSmall.copyWith(
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: AppDimensions.sm),
              Text(
                subtitle!,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: AppDimensions.xl),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Empty state for no matches
class AppNoMatches extends StatelessWidget {
  final VoidCallback? onCreateMatch;

  const AppNoMatches({super.key, this.onCreateMatch});

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      icon: Icons.sports_cricket_outlined,
      title: 'No Matches Available',
      subtitle: 'Start by creating a match or check back later',
      iconColor: AppColors.cricketGreenLight,
      action: onCreateMatch != null
          ? PrimaryButton(
              text: 'Create Match',
              onPressed: onCreateMatch!,
              icon: Icons.add_circle_outline,
            )
          : null,
    );
  }
}

/// Empty state for no series
class AppNoSeries extends StatelessWidget {
  const AppNoSeries({super.key});

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      icon: Icons.emoji_events_outlined,
      title: 'No Series Available',
      subtitle: 'Check back later for upcoming cricket series',
      iconColor: AppColors.accentGold,
    );
  }
}

/// Empty state for search results
class AppNoSearchResults extends StatelessWidget {
  final String query;

  const AppNoSearchResults({super.key, required this.query});

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      icon: Icons.search_off,
      title: 'No Results Found',
      subtitle: 'No matches found for "$query"',
      iconColor: AppColors.textSecondary,
    );
  }
}
