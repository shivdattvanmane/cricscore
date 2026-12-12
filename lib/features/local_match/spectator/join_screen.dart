/// CricScore Production — Join / Spectator Screen
/// Watch live matches by entering a 6-digit match code.

import 'package:flutter/material.dart';
import 'package:cricscore/core/constants/app_theme.dart';
import 'package:cricscore/core/database/firestore_service.dart';
import 'package:cricscore/core/widgets/custom_app_bar.dart';
import 'package:cricscore/core/widgets/loading_widget.dart';
import 'package:cricscore/core/widgets/error_widget.dart';
import 'package:cricscore/core/widgets/score_card.dart';

class JoinScreen extends StatefulWidget {
  final String matchCode;

  const JoinScreen({super.key, required this.matchCode});

  @override
  State<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends State<JoinScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  bool _isLoading = true;
  bool _matchFound = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _listenToMatch();
  }

  void _listenToMatch() {
    _firestoreService.watchMatch(widget.matchCode).listen((snapshot) {
      if (!mounted) return;

      if (snapshot.exists && snapshot.data() != null) {
        setState(() {
          _isLoading = false;
          _matchFound = true;
          _errorMessage = null;
        });
      } else {
        setState(() {
          _isLoading = false;
          _matchFound = false;
          _errorMessage =
              'No match found with code: ${widget.matchCode}';
        });
      }
    }, onError: (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _matchFound = false;
        _errorMessage = 'Error loading match: $error';
      });
    });
  }

  int _getInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'Live Match Spectator',
        leading: CustomBackButton(),
      ),
      body: _isLoading
          ? const AppLoadingPage(message: 'Loading match...')
          : !_matchFound
              ? AppError(
                  message: _errorMessage ?? 'Match not found',
                  onRetry: () {
                    setState(() {
                      _isLoading = true;
                      _matchFound = true;
                    });
                    _listenToMatch();
                  },
                )
              : StreamBuilder(
                  stream: _firestoreService.watchMatch(widget.matchCode),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData || !snapshot.data!.exists) {
                      return const AppLoadingPage();
                    }

                    final data = snapshot.data!.data()!;
                    final team1 = Map<String, dynamic>.from(
                      data['team1'] ?? {},
                    );
                    final team2 = Map<String, dynamic>.from(
                      data['team2'] ?? {},
                    );

                    final t1Name = team1['name']?.toString() ?? 'Team 1';
                    final t2Name = team2['name']?.toString() ?? 'Team 2';

                    final t1Score = _getInt(team1['score']);
                    final t1Wic = _getInt(team1['wickets']);
                    final t1Overs = _getInt(team1['overs']);
                    final t1Balls = _getInt(team1['balls']);

                    final t2Score = _getInt(team2['score']);
                    final t2Wic = _getInt(team2['wickets']);
                    final t2Overs = _getInt(team2['overs']);
                    final t2Balls = _getInt(team2['balls']);

                    final currentInning =
                        _getInt(data['currentInning']) == 0
                            ? 1
                            : _getInt(data['currentInning']);
                    final maxOvers =
                        _getInt(data['maxOvers']) == 0 ? 20 : _getInt(data['maxOvers']);
                    final target = _getInt(data['target']);
                    final result = data['result']?.toString() ?? '';
                    final status = data['status']?.toString() ?? 'ongoing';

                    final activeTeam = currentInning == 1 ? team1 : team2;
                    final recentBalls =
                        (activeTeam['recentBalls'] as List<dynamic>?)
                                ?.map((e) => e.toString())
                                .toList() ??
                            [];

                    return Center(
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 540),
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Top bar: match code + status
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                  horizontal: 16,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: AppDimensions.radiusLg,
                                  border: Border.all(
                                    color: AppColors.borderLight,
                                    width: 1,
                                  ),
                                  boxShadow: [AppTheme.cardShadow],
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.liveRedLight,
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            border: Border.all(
                                              color: AppColors.liveRed
                                                  .withValues(alpha: 0.3),
                                            ),
                                          ),
                                          child: const Row(
                                            children: [
                                              Icon(
                                                Icons.fiber_manual_record,
                                                color: AppColors.liveRed,
                                                size: 9,
                                              ),
                                              SizedBox(width: 4),
                                              Text(
                                                'LIVE',
                                                style: TextStyle(
                                                  color: AppColors.liveRed,
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          status.toUpperCase(),
                                          style: AppTextStyles.labelMedium
                                              .copyWith(
                                            color: AppColors.textSecondary,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceContainer,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        'Code: ${widget.matchCode}',
                                        style: AppTextStyles.labelMedium
                                            .copyWith(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.cricketGreenDark,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppDimensions.md),
                              // Scorecard
                              ScoreCard(
                                data: ScoreCardData(
                                  team1Name: t1Name,
                                  team2Name: t2Name,
                                  team1Score: t1Score,
                                  team1Wickets: t1Wic,
                                  team1Overs: t1Overs,
                                  team1Balls: t1Balls,
                                  team2Score: t2Score,
                                  team2Wickets: t2Wic,
                                  team2Overs: t2Overs,
                                  team2Balls: t2Balls,
                                  currentInning: currentInning,
                                  maxOvers: maxOvers,
                                  target: target > 0 ? target : null,
                                  result: result.isNotEmpty ? result : null,
                                  recentBalls: recentBalls.cast<String>(),
                                ),
                              ),
                              const SizedBox(height: AppDimensions.md),
                              // Commentary feed
                              if ((data['ballByBall'] as List<dynamic>? ?? [])
                                  .isNotEmpty)
                                Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: AppDimensions.radiusLg,
                                    border: Border.all(
                                      color: AppColors.borderLight,
                                      width: 1,
                                    ),
                                    boxShadow: [AppTheme.cardShadow],
                                  ),
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.comment_outlined,
                                            size: 18,
                                            color: AppColors.cricketGreen,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            'Live Commentary Feed',
                                            style: AppTextStyles
                                                .titleMedium.copyWith(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Divider(
                                        height: 18,
                                        color: AppColors.divider,
                                      ),
                                      ...(data['ballByBall'] as List<dynamic>?
                                              ?? [])
                                          .cast<String>()
                                          .reversed
                                          .take(10)
                                          .map(
                                        (log) => Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 4,
                                          ),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Icon(
                                                Icons.sports_cricket,
                                                size: 14,
                                                color: AppColors.cricketGreenLight,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  log.toString(),
                                                  style: AppTextStyles
                                                      .bodyMedium.copyWith(
                                                    fontSize: 13,
                                                    color: AppColors.textPrimary,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
