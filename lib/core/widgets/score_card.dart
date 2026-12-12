/// CricScore Production — Score Card
/// Modern scorecard for live match scoring and spectator views.

import 'package:flutter/material.dart';
import 'package:cricscore/core/constants/app_theme.dart';
import 'package:cricscore/core/utils/flag_helper.dart';

/// Score card data
class ScoreCardData {
  final String team1Name;
  final String team2Name;
  final int team1Score;
  final int team1Wickets;
  final int team1Overs;
  final int team1Balls;
  final int team2Score;
  final int team2Wickets;
  final int team2Overs;
  final int team2Balls;
  final int currentInning;
  final int maxOvers;
  final int? target;
  final String? result;
  final List<String> recentBalls;
  final String? team1Img;
  final String? team2Img;

  ScoreCardData({
    required this.team1Name,
    required this.team2Name,
    required this.team1Score,
    required this.team1Wickets,
    required this.team1Overs,
    required this.team1Balls,
    required this.team2Score,
    required this.team2Wickets,
    required this.team2Overs,
    required this.team2Balls,
    required this.currentInning,
    required this.maxOvers,
    this.target,
    this.result,
    this.recentBalls = const [],
    this.team1Img,
    this.team2Img,
  });

  bool get isInning1 => currentInning == 1;
  int get targetRuns => target ?? 0;
  int get team1RunRate {
    final totalOvers = team1Overs + (team1Balls / 6.0);
    if (totalOvers <= 0) return 0;
    return (team1Score / totalOvers).round();
  }
  int get team2RunRate {
    final totalOvers = team2Overs + (team2Balls / 6.0);
    if (totalOvers <= 0) return 0;
    return (team2Score / totalOvers).round();
  }
}

/// Modern scorecard widget
class ScoreCard extends StatelessWidget {
  final ScoreCardData data;

  const ScoreCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppDimensions.radiusLg,
        border: Border.all(color: AppColors.borderLight, width: 1),
        boxShadow: [AppTheme.cardShadow],
      ),
      padding: const EdgeInsets.all(AppDimensions.lg),
      child: Column(
        children: [
          // Innings indicator + match code
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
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
                  'Innings ${data.currentInning}',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.cricketGreen,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.md),
          // Teams row
          Row(
            children: [
              // Team 1
              Expanded(
                child: _buildTeamColumn(
                  team: _TeamInfo(
                    name: data.team1Name,
                    imgUrl: data.team1Img,
                    score: data.team1Score,
                    wickets: data.team1Wickets,
                    overs: data.team1Overs,
                    balls: data.team1Balls,
                    isBatting: data.currentInning == 1,
                  ),
                  maxOvers: data.maxOvers,
                  showCRR: data.currentInning == 1,
                ),
              ),
              // Divider
              Container(
                width: 1,
                height: 80,
                color: AppColors.borderLight,
              ),
              // Team 2
              Expanded(
                child: _buildTeamColumn(
                  team: _TeamInfo(
                    name: data.team2Name,
                    imgUrl: data.team2Img,
                    score: data.team2Score,
                    wickets: data.team2Wickets,
                    overs: data.team2Overs,
                    balls: data.team2Balls,
                    isBatting: data.currentInning == 2,
                  ),
                  maxOvers: data.maxOvers,
                  showCRR: data.currentInning == 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.md),
          // Target / result
          if (data.target != null && data.target! > 0) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                data.result != null && data.result!.isNotEmpty
                    ? data.result!
                    : '${data.team2Name} need ${data.target! - data.team2Score} runs to win',
                style: AppTextStyles.titleMedium.copyWith(
                  color: AppColors.cricketGreenDark,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: AppDimensions.md),
          ],
          // Recent balls
          if (data.recentBalls.isNotEmpty) ...[
            const Divider(height: 1, color: AppColors.divider),
            const SizedBox(height: AppDimensions.sm),
            Row(
              children: [
                Text(
                  'Recent: ',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: data.recentBalls.reversed.take(12).map((b) {
                        return _ballBadge(b);
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTeamColumn({
    required _TeamInfo team,
    required int maxOvers,
    required bool showCRR,
  }) {
    final isBatting = team.isBatting;
    final runRate = isBatting
        ? (data.currentInning == 1 ? data.team1RunRate : data.team2RunRate)
        : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        FlagHelper.buildTeamFlag(
          teamName: team.name,
          imgUrl: team.imgUrl,
          size: 44,
        ),
        const SizedBox(height: AppDimensions.sm),
        Text(
          team.name,
          style: AppTextStyles.titleMedium.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: AppDimensions.xs),
        if (isBatting)
          Text(
            '${team.score} / ${team.wickets}',
            style: AppTextStyles.scoreLarge.copyWith(
              fontSize: 32,
            ),
          )
        else
          Text(
            team.score == 0 && team.wickets == 0
                ? 'Yet to bat'
                : '${team.score} / ${team.wickets}',
            style: AppTextStyles.scoreMedium.copyWith(
              fontSize: 22,
              color: (team.score == 0 && team.wickets == 0)
                  ? AppColors.textSecondary
                  : AppColors.cricketGreenDark,
            ),
          ),
        Text(
          '(${team.overs}.${team.balls} / $maxOvers)',
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        if (showCRR)
          Text(
            'CRR: $runRate',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }

  Widget _ballBadge(String ball) {
    Color badgeColor = AppColors.textPrimary;
    Color bgColor = AppColors.surfaceVariant;

    switch (ball) {
      case 'W':
        badgeColor = AppColors.liveRed;
        bgColor = AppColors.liveRedLight;
        break;
      case '4':
        badgeColor = AppColors.cricketGreen;
        bgColor = AppColors.cricketGreenExtraLight;
        break;
      case '6':
        badgeColor = const Color(0xFFB78103);
        bgColor = AppColors.accentGoldLight;
        break;
      case 'NB':
      case 'WD':
        badgeColor = const Color(0xFFE65100);
        bgColor = const Color(0xFFFFF3E0);
        break;
      default:
        badgeColor = AppColors.textPrimary;
        bgColor = AppColors.surfaceVariant;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 3),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: badgeColor.withValues(alpha: 0.3),
          width: 0.8,
        ),
      ),
      child: Text(
        ball,
        style: TextStyle(
          fontWeight: FontWeight.w800,
          color: badgeColor,
          fontSize: 11,
        ),
      ),
    );
  }
}

/// Helper class for team info
class _TeamInfo {
  final String name;
  final String? imgUrl;
  final int score;
  final int wickets;
  final int overs;
  final int balls;
  final bool isBatting;

  _TeamInfo({
    required this.name,
    this.imgUrl,
    required this.score,
    required this.wickets,
    required this.overs,
    required this.balls,
    this.isBatting = false,
  });
}
