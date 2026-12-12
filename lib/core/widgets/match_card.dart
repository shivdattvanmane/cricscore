/// CricScore Production — Match Card
/// Modern match card for international matches dashboard.

import 'package:flutter/material.dart';
import 'package:cricscore/core/constants/app_theme.dart';
import 'package:cricscore/core/utils/flag_helper.dart';

/// Match data model for card display
class MatchCardData {
  final String id;
  final String team1Name;
  final String team2Name;
  final String? team1Img;
  final String? team2Img;
  final String matchType;
  final String status;
  final bool isLive;
  final bool isEnded;
  final int? team1Score;
  final int? team1Wickets;
  final int? team1Overs;
  final int? team1Balls;
  final int? team2Score;
  final int? team2Wickets;
  final int? team2Overs;
  final int? team2Balls;
  final String? venue;
  final String? dateTime;

  MatchCardData({
    required this.id,
    required this.team1Name,
    required this.team2Name,
    this.team1Img,
    this.team2Img,
    required this.matchType,
    required this.status,
    this.isLive = false,
    this.isEnded = false,
    this.team1Score,
    this.team1Wickets,
    this.team1Overs,
    this.team1Balls,
    this.team2Score,
    this.team2Wickets,
    this.team2Overs,
    this.team2Balls,
    this.venue,
    this.dateTime,
  });
}

/// Modern match card widget
class MatchCard extends StatelessWidget {
  final MatchCardData data;
  final VoidCallback onTap;

  const MatchCard({super.key, required this.data, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.md),
      child: Material(
        color: AppColors.surface,
        borderRadius: AppDimensions.radiusLg,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppDimensions.radiusLg,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: AppDimensions.radiusLg,
              border: Border.all(
                color: data.isLive
                    ? AppColors.cricketGreenLight.withValues(alpha: 0.4)
                    : AppColors.borderLight,
                width: data.isLive ? 1.5 : 1.0,
              ),
              boxShadow: [AppTheme.cardShadow],
            ),
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top bar: format badge + status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Format badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      data.matchType,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.cricketGreen,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  // Status badge
                  _buildStatusBadge(),
                ],
              ),
              const SizedBox(height: AppDimensions.md),
              // Teams row
              Row(
                children: [
                  // Team 1
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        FlagHelper.buildTeamFlag(
                          teamName: data.team1Name,
                          imgUrl: data.team1Img,
                          size: 40,
                        ),
                        const SizedBox(height: AppDimensions.sm),
                        Text(
                          data.team1Name,
                          style: AppTextStyles.titleMedium.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppDimensions.xs),
                        Text(
                          data.team1Score != null
                              ? '${data.team1Score}/${data.team1Wickets ?? 0}'
                              : 'Yet to bat',
                          style: AppTextStyles.scoreMedium.copyWith(
                            fontSize: 18,
                            color: data.team1Score != null
                                ? AppColors.cricketGreenDark
                                : AppColors.textSecondary,
                          ),
                        ),
                        if (data.team1Overs != null)
                          Text(
                            '(${data.team1Overs}.${data.team1Balls ?? 0})',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  // VS separator
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: const Text(
                      'VS',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  // Team 2
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        FlagHelper.buildTeamFlag(
                          teamName: data.team2Name,
                          imgUrl: data.team2Img,
                          size: 40,
                        ),
                        const SizedBox(height: AppDimensions.sm),
                        Text(
                          data.team2Name,
                          style: AppTextStyles.titleMedium.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppDimensions.xs),
                        Text(
                          data.team2Score != null
                              ? '${data.team2Score}/${data.team2Wickets ?? 0}'
                              : 'Yet to bat',
                          style: AppTextStyles.scoreMedium.copyWith(
                            fontSize: 18,
                            color: data.team2Score != null
                                ? AppColors.cricketGreenDark
                                : AppColors.textSecondary,
                          ),
                        ),
                        if (data.team2Overs != null)
                          Text(
                            '(${data.team2Overs}.${data.team2Balls ?? 0})',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.md),
              const Divider(
                height: 1,
                color: AppColors.divider,
              ),
              const SizedBox(height: AppDimensions.sm),
              // Venue & status footer
              if (data.venue != null && data.venue!.isNotEmpty) ...[
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: AppDimensions.xs),
                    Expanded(
                      child: Text(
                        data.venue!,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
              ],
              Row(
                children: [
                  Expanded(
                    child: Text(
                      data.status,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: data.isLive
                            ? AppColors.liveRed
                            : AppColors.cricketGreenDark,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Scorecard',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.cricketGreen,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.chevron_right,
                        size: 16,
                        color: AppColors.cricketGreen,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
    ),
    );
  }

  Widget _buildStatusBadge() {
    Color bgColor;
    Color textColor;
    String text;
    IconData icon;

    if (data.isLive) {
      bgColor = AppColors.liveRedLight;
      textColor = AppColors.liveRed;
      text = 'LIVE';
      icon = Icons.fiber_manual_record;
    } else if (data.isEnded) {
      bgColor = AppColors.surfaceContainer;
      textColor = AppColors.textSecondary;
      text = 'RESULT';
      icon = Icons.check_circle_outline;
    } else {
      bgColor = AppColors.accentGoldLight;
      textColor = const Color(0xFFB78103);
      text = 'UPCOMING';
      icon = Icons.schedule;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: (data.isLive ? AppColors.liveRed : AppColors.borderMedium)
              .withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: textColor),
          const SizedBox(width: 4),
          Text(
            text,
            style: AppTextStyles.labelSmall.copyWith(
              color: textColor,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
