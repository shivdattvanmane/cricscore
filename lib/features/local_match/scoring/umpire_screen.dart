/// CricScore Production — Umpire Screen
/// Live match scoring console with real-time Firestore sync.

import 'package:flutter/material.dart';
import 'package:cricscore/core/constants/app_theme.dart';
import 'package:cricscore/core/database/firestore_service.dart';
import 'package:cricscore/core/utils/match_code_generator.dart';
import 'package:cricscore/core/widgets/custom_app_bar.dart';
import 'package:cricscore/core/widgets/custom_button.dart';
import 'package:cricscore/core/widgets/loading_widget.dart';
import 'package:cricscore/core/widgets/score_card.dart';
import 'package:cricscore/core/utils/flag_helper.dart';
import 'package:cricscore/features/local_match/spectator/join_screen.dart';

class UmpireScreen extends StatefulWidget {
  final String team1Name;
  final String team2Name;
  final int maxOvers;
  final String? matchCode;

  const UmpireScreen({
    super.key,
    required this.team1Name,
    required this.team2Name,
    required this.maxOvers,
    this.matchCode,
  });

  @override
  State<UmpireScreen> createState() => _UmpireScreenState();
}

class _UmpireScreenState extends State<UmpireScreen> {
  // Local scoring state
  int _score = 0;
  int _wickets = 0;
  int _overs = 0;
  int _balls = 0;
  int _currentInning = 1;
  int _team1FinalScore = 0;
  int _widesCount = 0;
  int _noBallsCount = 0;
  List<String> _recentBalls = [];

  final FirestoreService _firestoreService = FirestoreService();
  late String _activeMatchCode;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _activeMatchCode = widget.matchCode ?? generateMatchCode();
    _initFirestoreListener();
  }

  void _initFirestoreListener() {
    _firestoreService.watchMatch(_activeMatchCode).listen((snapshot) {
      if (!mounted || !snapshot.exists) return;

      final data = snapshot.data()!;
      final serverInning = (data['currentInning'] as num?)?.toInt() ?? 1;

      // Sync currentInning from server (fixes H6 - multi-device sync)
      if (serverInning != _currentInning) {
        setState(() {
          _currentInning = serverInning;
        });
      }

      final inningField = _currentInning == 1 ? 'team1' : 'team2';
      final tData = data[inningField] as Map<String, dynamic>?;

      if (tData != null) {
        setState(() {
          _score = (tData['score'] as num?)?.toInt() ?? _score;
          _wickets = (tData['wickets'] as num?)?.toInt() ?? _wickets;
          _overs = (tData['overs'] as num?)?.toInt() ?? _overs;
          _balls = (tData['balls'] as num?)?.toInt() ?? _balls;
          _recentBalls = List<String>.from(tData['recentBalls'] ?? []);
        });
      }

      // Sync team1 final score for inning 2 target calculation
      if (_currentInning == 2 && data['team1'] != null) {
        final team1Data = Map<String, dynamic>.from(data['team1']);
        setState(() {
          _team1FinalScore = (team1Data['score'] as num?)?.toInt() ?? 0;
        });
      }

      _isInitialized = true;
    });
  }

  Future<void> _updateFirestoreScore({
    String? ballLabel,
    String? matchStatus,
    String? resultText,
    int? target,
  }) async {
    if (ballLabel != null) {
      _recentBalls.add(ballLabel);
      if (_recentBalls.length > 18) {
        _recentBalls.removeAt(0);
      }
    }

    // Only set target once when inning 1 ends
    int? finalTarget = target;
    if (_currentInning == 1 &&
        (_overs >= widget.maxOvers || _wickets >= 10)) {
      final existingTarget = _score + 1;
      finalTarget = existingTarget;
    }

    final result = await _firestoreService.updateMatchScore(
      matchCode: _activeMatchCode,
      currentInning: _currentInning,
      score: _score,
      wickets: _wickets,
      overs: _overs,
      balls: _balls,
      recentBalls: _recentBalls,
      widesCount: _widesCount,
      noBallsCount: _noBallsCount,
      matchStatus: matchStatus,
      resultText: resultText,
      target: finalTarget,
    );

    if (!mounted) return;
    if (result.isFailure) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Sync error: ${result.error}'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _addRuns(int runs) {
    // Check if match is over
    if (_isInningsOver()) return;

    setState(() {
      _score += runs;

      // Wides and no-balls don't count as legal balls
      // Normal runs increment ball count
      if (runs != -1) {
        // -1 indicates wide/no-ball (handled separately)
        _balls++;
        if (_balls == 6) {
          _balls = 0;
          _overs++;
        }
      }

      _checkInningsStatus();
    });

    _updateFirestoreScore(ballLabel: runs == 0 ? '•' : '$runs');
  }

  void _addWide() {
    if (_isInningsOver()) return;
    setState(() {
      _score++;
      _widesCount++;
      // Wide doesn't count as a legal ball - no ball increment
    });
    _updateFirestoreScore(ballLabel: 'WD');
  }

  void _addNoBall() {
    if (_isInningsOver()) return;
    setState(() {
      _score++;
      _noBallsCount++;
      // No-ball doesn't count as a legal ball - no ball increment
    });
    _updateFirestoreScore(ballLabel: 'NB');
  }

  void _addWicket() {
    if (_wickets >= 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All Out!'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_isInningsOver()) return;

    setState(() {
      _wickets++;
      _balls++;
      if (_balls == 6) {
        _balls = 0;
        _overs++;
      }
      _checkInningsStatus();
    });
    _updateFirestoreScore(ballLabel: 'W');
  }

  void _undoRun() {
    if (_score <= 0) return;

    setState(() {
      _score--;
      // Rollback ball if last delivery was a legal run
      if (_recentBalls.isNotEmpty &&
          _recentBalls.last != 'W' &&
          _recentBalls.last != 'WD' &&
          _recentBalls.last != 'NB') {
        _balls--;
        if (_balls < 0) {
          _balls = 5;
          _overs = (_overs > 0) ? _overs - 1 : 0;
        }
        _recentBalls.removeLast();
      } else {
        _recentBalls.removeLast();
      }
    });
    _updateFirestoreScore();
  }

  void _undoWicket() {
    if (_wickets <= 0) return;

    setState(() {
      _wickets--;
      // Rollback ball (wicket is a legal delivery)
      _balls--;
      if (_balls < 0) {
        _balls = 5;
        _overs = (_overs > 0) ? _overs - 1 : 0;
      }
      if (_recentBalls.isNotEmpty && _recentBalls.last == 'W') {
        _recentBalls.removeLast();
      }
    });
    _updateFirestoreScore();
  }

  bool _isInningsOver() {
    return _overs >= widget.maxOvers || _wickets >= 10;
  }

  void _checkInningsStatus() {
    if (_currentInning == 1) {
      if (_isInningsOver()) {
        _team1FinalScore = _score;
        _showInningsBreakDialog();
      }
    } else if (_currentInning == 2) {
      final target = _team1FinalScore + 1;
      if (_score >= target && _wickets < 10) {
        _finishMatch('${widget.team2Name} won by ${10 - _wickets} wickets!');
      } else if (_isInningsOver()) {
        if (_score == _team1FinalScore) {
          _finishMatch('Match Tied!');
        } else {
          _finishMatch(
            '${widget.team1Name} won by ${_team1FinalScore - _score} runs!',
          );
        }
      }
    }
  }

  void _showInningsBreakDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppDimensions.radiusLg,
        ),
        title: Text(
          'Innings Complete',
          style: AppTextStyles.headlineSmall.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          '${widget.team1Name} scored $_score/$_wickets in $_overs.$_balls overs.\n\n'
          'Target for ${widget.team2Name}: ${_score + 1} runs.',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          PrimaryButton(
            text: 'Start 2nd Innings',
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _currentInning = 2;
                _score = 0;
                _wickets = 0;
                _overs = 0;
                _balls = 0;
                _widesCount = 0;
                _noBallsCount = 0;
                _recentBalls = [];
              });
              _updateFirestoreScore(
                matchStatus: 'ongoing',
                target: _team1FinalScore + 1,
              );
            },
          ),
        ],
      ),
    );
  }

  void _finishMatch(String result) {
    String winner = result.contains('won by') &&
            result.contains('${widget.team1Name} won')
        ? widget.team1Name
        : result.contains('won by') &&
                result.contains('${widget.team2Name} won')
            ? widget.team2Name
            : '';

    _firestoreService.completeMatch(
      matchCode: _activeMatchCode,
      result: result,
      winner: winner,
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppDimensions.radiusLg,
        ),
        title: Row(
          children: [
            const Icon(
              Icons.emoji_events,
              color: AppColors.accentGold,
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              'Match Finished',
              style: AppTextStyles.headlineSmall.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        content: Text(
          result,
          style: AppTextStyles.bodyLarge.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.cricketGreenDark,
          ),
        ),
        actions: [
          PrimaryButton(
            text: 'Exit Scoring',
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRunButton(int runs, String label) {
    final isFour = runs == 4;
    final isSix = runs == 6;

    Color bg = AppColors.surfaceVariant;
    Color fg = AppColors.textPrimary;
    Color borderC = AppColors.borderLight;

    if (isFour) {
      bg = AppColors.cricketGreenExtraLight;
      fg = AppColors.cricketGreenDark;
      borderC = AppColors.cricketGreenLight;
    } else if (isSix) {
      bg = AppColors.accentGoldLight;
      fg = const Color(0xFFB78103);
      borderC = AppColors.accentGold;
    }

    return InkWell(
      onTap: _isInningsOver() ? null : () => _addRuns(runs),
      borderRadius: AppDimensions.radiusFull,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: bg,
          shape: BoxShape.circle,
          border: Border.all(color: borderC, width: 1.2),
          boxShadow: [AppTheme.cardShadow],
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: runs == 0 ? 11 : 18,
              fontWeight: FontWeight.w800,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final battingTeam = _currentInning == 1 ? widget.team1Name : widget.team2Name;
    final bowlingTeam = _currentInning == 1 ? widget.team2Name : widget.team1Name;
    final target = _team1FinalScore + 1;
    final ballsRemaining = _currentInning == 2
        ? (widget.maxOvers * 6) - (_overs * 6 + _balls)
        : 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: '$battingTeam vs $bowlingTeam',
        actions: [
          IconButton(
            icon: const Icon(
              Icons.remove_red_eye_outlined,
              color: AppColors.cricketGreen,
            ),
            tooltip: 'Live Spectator View',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => JoinScreen(
                    matchCode: _activeMatchCode,
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isInitialized
          ? Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 540),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Scorecard
                    ScoreCard(
                      data: ScoreCardData(
                        team1Name: widget.team1Name,
                        team2Name: widget.team2Name,
                        team1Score: _currentInning == 1 ? _score : _team1FinalScore,
                        team1Wickets: _currentInning == 1 ? _wickets : 10,
                        team1Overs: _currentInning == 1 ? _overs : widget.maxOvers,
                        team1Balls: _currentInning == 1 ? _balls : 0,
                        team2Score: _currentInning == 2 ? _score : 0,
                        team2Wickets: _currentInning == 2 ? _wickets : 0,
                        team2Overs: _currentInning == 2 ? _overs : 0,
                        team2Balls: _currentInning == 2 ? _balls : 0,
                        currentInning: _currentInning,
                        maxOvers: widget.maxOvers,
                        target: _currentInning == 2 ? target : null,
                        result: _currentInning == 2 && _isInningsOver() && _score < target
                            ? '${widget.team1Name} won by ${target - _score} runs!'
                            : null,
                        recentBalls: _recentBalls,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.lg),
                    // Big score display
                    Container(
                      padding: const EdgeInsets.all(AppDimensions.md),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppDimensions.radiusLg,
                        border: Border.all(color: AppColors.borderLight, width: 1),
                        boxShadow: [AppTheme.cardShadow],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              FlagHelper.buildTeamFlag(
                                teamName: battingTeam,
                                size: 28,
                              ),
                              const SizedBox(width: AppDimensions.sm),
                              Text(
                                '$battingTeam Batting',
                                style: AppTextStyles.headlineSmall.copyWith(
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppDimensions.md),
                          Text(
                            '$_score / $_wickets',
                            style: AppTextStyles.scoreLarge.copyWith(
                              fontSize: 56,
                            ),
                          ),
                          Text(
                            'Overs: $_overs.$_balls / ${widget.maxOvers}',
                            style: AppTextStyles.titleMedium.copyWith(
                              fontSize: 16,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (_currentInning == 2) ...[
                            const SizedBox(height: AppDimensions.md),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceContainer,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Target: $target | Need ${target - _score} in $ballsRemaining balls',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.cricketGreenDark,
                                ),
                              ),
                            ),
                          ],
                          if (_recentBalls.isNotEmpty) ...[
                            const SizedBox(height: AppDimensions.md),
                            const Divider(height: 1, color: AppColors.divider),
                            const SizedBox(height: AppDimensions.sm),
                            Row(
                              children: [
                                Text(
                                  'Recent Deliveries',
                                  style: AppTextStyles.labelMedium.copyWith(
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppDimensions.sm),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: _recentBalls.reversed.take(12).map((b) {
                                  Color badgeColor = AppColors.textPrimary;
                                  Color bgColor = AppColors.surfaceVariant;

                                  if (b == 'W') {
                                    badgeColor = AppColors.liveRed;
                                    bgColor = AppColors.liveRedLight;
                                  } else if (b == '4') {
                                    badgeColor = AppColors.cricketGreen;
                                    bgColor = AppColors.cricketGreenExtraLight;
                                  } else if (b == '6') {
                                    badgeColor = const Color(0xFFB78103);
                                    bgColor = AppColors.accentGoldLight;
                                  } else if (b == 'NB' || b == 'WD') {
                                    badgeColor = const Color(0xFFE65100);
                                    bgColor = const Color(0xFFFFF3E0);
                                  }

                                  return Container(
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 3,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: bgColor,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: badgeColor.withValues(alpha: 0.3),
                                      ),
                                    ),
                                    child: Text(
                                      b,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: badgeColor,
                                        fontSize: 13,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDimensions.lg),
                    // Run buttons
                    Text(
                      'Score Runs',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppDimensions.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildRunButton(0, '0 •'),
                        _buildRunButton(1, '1'),
                        _buildRunButton(2, '2'),
                        _buildRunButton(3, '3'),
                        _buildRunButton(4, '4'),
                        _buildRunButton(6, '6'),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.lg),
                    // Extras & wickets
                    Text(
                      'Extras & Wicket',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppDimensions.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        SecondaryButton(
                          text: 'No Ball',
                          onPressed: _addNoBall,
                        ),
                        SecondaryButton(
                          text: 'Wide',
                          onPressed: _addWide,
                        ),
                        PrimaryButton(
                          text: 'WICKET',
                          onPressed: _addWicket,
                          backgroundColor: AppColors.liveRed,
                          width: 100,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.lg),
                    // Undo buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _undoRun,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textSecondary,
                            side: const BorderSide(
                              color: AppColors.borderLight,
                            ),
                          ),
                          icon: const Icon(Icons.undo, size: 16),
                          label: const Text('-1 Run'),
                        ),
                        const SizedBox(width: AppDimensions.md),
                        OutlinedButton.icon(
                          onPressed: _undoWicket,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.liveRed,
                            side: BorderSide(
                              color: AppColors.liveRed.withValues(alpha: 0.5),
                            ),
                          ),
                          icon: const Icon(Icons.undo, size: 16),
                          label: const Text('-1 Wicket'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )
          : const AppLoadingPage(message: 'Initialising match...'),
    );
  }
}
