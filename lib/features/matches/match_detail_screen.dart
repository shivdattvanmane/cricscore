/// CricScore Production — Match Detail & Scorecard Screen
/// Displays detailed live scorecard (batsman names, bowler names, overs, strike rates,
/// economy), live crease summary, match info, and team squads.

import 'package:flutter/material.dart';
import 'package:cricscore/core/constants/app_theme.dart';
import 'package:cricscore/core/network/cricapi_service.dart';
import 'package:cricscore/core/utils/flag_helper.dart';
import 'package:cricscore/core/widgets/custom_app_bar.dart';
import 'package:cricscore/core/widgets/loading_widget.dart';
import 'package:cricscore/features/matches/match_detail_models.dart';

class MatchDetailScreen extends StatefulWidget {
  final String matchId;
  final Map<String, dynamic>? initialMatchData;
  final CricApiService? apiService;

  const MatchDetailScreen({
    super.key,
    required this.matchId,
    this.initialMatchData,
    this.apiService,
  });

  @override
  State<MatchDetailScreen> createState() => _MatchDetailScreenState();
}

class _MatchDetailScreenState extends State<MatchDetailScreen>
    with SingleTickerProviderStateMixin {
  late final CricApiService _apiService;
  late final bool _ownsApiService;
  late TabController _tabController;

  MatchDetailData? _detail;
  bool _isLoading = true;
  String? _feedNote;
  int _selectedInningIndex = -1; // -1 = All innings

  @override
  void initState() {
    super.initState();
    _ownsApiService = widget.apiService == null;
    _apiService = widget.apiService ?? CricApiService();
    _tabController = TabController(length: 2, vsync: this);
    if (widget.initialMatchData != null) {
      _detail = MatchDetailData.fromJson(widget.initialMatchData!);
    }
    _fetchDetails();
  }

  @override
  void dispose() {
    _tabController.dispose();
    if (_ownsApiService) {
      _apiService.dispose();
    }
    super.dispose();
  }

  Future<void> _fetchDetails() async {
    setState(() {
      _isLoading = true;
      _feedNote = null;
    });

    try {
      final scorecardRes = await _apiService.fetchMatchScorecard(widget.matchId);
      Map<String, dynamic>? scorecardPayload;
      if (scorecardRes.isSuccess &&
          scorecardRes.data != null &&
          scorecardRes.data!['data'] is Map) {
        scorecardPayload =
            Map<String, dynamic>.from(scorecardRes.data!['data'] as Map);
      }

      Map<String, dynamic>? infoPayload;
      // Fetch match_info when scorecard lacked details or failed (e.g. upcoming match)
      final needsInfo = scorecardPayload == null ||
          (scorecardPayload['tossWinner'] == null &&
              scorecardPayload['venue'] == null);
      if (needsInfo) {
        final infoRes = await _apiService.fetchMatchInfo(widget.matchId);
        if (infoRes.isSuccess &&
            infoRes.data != null &&
            infoRes.data!['data'] is Map) {
          infoPayload = Map<String, dynamic>.from(infoRes.data!['data'] as Map);
        }
      }

      if (!mounted) return;

      final combined = <String, dynamic>{
        if (widget.initialMatchData != null) ...widget.initialMatchData!,
        if (infoPayload != null) ...infoPayload,
        if (scorecardPayload != null) ...scorecardPayload,
      };

      if (combined.isNotEmpty) {
        setState(() {
          _detail = MatchDetailData.fromJson(
            combined,
            fallbackSummary: widget.initialMatchData,
          );
          _isLoading = false;
          if (scorecardRes.isFailure && !(_detail?.hasScorecard ?? false)) {
            _feedNote = scorecardRes.error?.message;
          }
        });
      } else {
        setState(() {
          _isLoading = false;
          _feedNote = scorecardRes.error?.message ?? 'Could not load match details';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _feedNote = 'Error loading details: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final detail = _detail;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: detail != null
            ? '${detail.team1Short} vs ${detail.team2Short}'
            : 'Match Center',
        leading: const CustomBackButton(),
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(child: AppInlineLoading(size: 18)),
            )
          else
            CustomRefreshButton(onPressed: _fetchDetails),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(10),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: AppColors.cricketGreen,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.cricketGreen.withValues(alpha: 0.25),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: Colors.white,
              unselectedLabelColor: AppColors.textSecondary,
              labelStyle: AppTextStyles.labelMedium.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
              unselectedLabelStyle: AppTextStyles.labelMedium.copyWith(
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
              tabs: const [
                Tab(text: 'Scorecard'),
                Tab(text: 'Info & Squads'),
              ],
            ),
          ),
        ),
      ),
      body: detail == null && _isLoading
          ? const AppLoading(message: 'Loading live scorecard...')
          : detail == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      _feedNote ?? 'Match details unavailable',
                      style: AppTextStyles.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildScorecardTab(detail),
                    _buildInfoAndSquadsTab(detail),
                  ],
                ),
    );
  }

  Widget _buildScorecardTab(MatchDetailData detail) {
    final visibleInnings = _selectedInningIndex >= 0 &&
            _selectedInningIndex < detail.scorecards.length
        ? [detail.scorecards[_selectedInningIndex]]
        : detail.scorecards;

    return RefreshIndicator(
      onRefresh: _fetchDetails,
      color: AppColors.cricketGreen,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildMatchHeaderCard(detail),
              const SizedBox(height: AppDimensions.md),

              if (_isLoading && !detail.hasScorecard)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: AppLoading(message: 'Fetching batting & bowling stats...'),
                )
              else if (detail.hasScorecard) ...[
                // Active Crease Highlight for live matches
                if (detail.isLive) ...[
                  _buildCurrentCreaseCard(detail.scorecards.last),
                  const SizedBox(height: AppDimensions.md),
                ],

                // Inning filter pills when multiple innings exist
                if (detail.scorecards.length > 1) ...[
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildInningChip('All Innings', -1),
                        const SizedBox(width: 8),
                        for (int i = 0; i < detail.scorecards.length; i++) ...[
                          _buildInningChip(
                            detail.scorecards[i].inningTitle,
                            i,
                          ),
                          if (i < detail.scorecards.length - 1)
                            const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimensions.md),
                ],

                // Innings cards
                ...visibleInnings.map(
                  (inning) => Padding(
                    padding: const EdgeInsets.only(bottom: AppDimensions.md),
                    child: _buildInningScorecardCard(inning),
                  ),
                ),
              ] else
                _buildNoScorecardCard(detail),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInningChip(String label, int index) {
    final isSelected = _selectedInningIndex == index;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _selectedInningIndex = index),
      selectedColor: AppColors.cricketGreen,
      backgroundColor: AppColors.surface,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textPrimary,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        fontSize: 12,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected ? AppColors.cricketGreen : AppColors.borderLight,
        ),
      ),
      showCheckmark: false,
    );
  }

  Widget _buildMatchHeaderCard(MatchDetailData detail) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppDimensions.radiusLg,
        border: Border.all(
          color: detail.isLive
              ? AppColors.cricketGreenLight.withValues(alpha: 0.45)
              : AppColors.borderLight,
          width: detail.isLive ? 1.5 : 1,
        ),
        boxShadow: [AppTheme.cardShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top row: format + status pill
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  detail.matchType,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.cricketGreen,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              _buildStatusPill(detail),
            ],
          ),
          const SizedBox(height: AppDimensions.sm),

          // Match Title
          Text(
            detail.name,
            style: AppTextStyles.titleMedium.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppDimensions.md),

          // Teams & Inning Scores Summary
          Row(
            children: [
              Expanded(
                child: _buildHeaderTeamBlock(
                  teamName: detail.team1Name,
                  imgUrl: detail.team1Img,
                  scores: _scoresForTeam(
                    detail.inningScores,
                    detail.team1Name,
                    detail.team1Short,
                    0,
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
              Expanded(
                child: _buildHeaderTeamBlock(
                  teamName: detail.team2Name,
                  imgUrl: detail.team2Img,
                  scores: _scoresForTeam(
                    detail.inningScores,
                    detail.team2Name,
                    detail.team2Short,
                    1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.md),

          // Match status / result banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: detail.isLive
                  ? AppColors.liveRedLight
                  : AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  detail.isLive
                      ? Icons.sensors
                      : detail.matchEnded
                          ? Icons.emoji_events_outlined
                          : Icons.schedule,
                  size: 16,
                  color: detail.isLive
                      ? AppColors.liveRed
                      : AppColors.cricketGreenDark,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    detail.status,
                    style: AppTextStyles.labelMedium.copyWith(
                      color: detail.isLive
                          ? AppColors.liveRed
                          : AppColors.cricketGreenDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (detail.venue.isNotEmpty) ...[
            const SizedBox(height: AppDimensions.sm),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    detail.venue,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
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

  List<InningSummaryScore> _scoresForTeam(
    List<InningSummaryScore> allScores,
    String teamName,
    String shortName,
    int fallbackIndex,
  ) {
    final lowerName = teamName.toLowerCase();
    final lowerShort = shortName.toLowerCase();
    final matched = allScores.where((s) {
      final inn = s.inning.toLowerCase();
      return inn.contains(lowerName) ||
          (lowerShort.length >= 2 && inn.contains(lowerShort));
    }).toList();
    if (matched.isNotEmpty) return matched;

    if (fallbackIndex < allScores.length && allScores.length <= 2) {
      return [allScores[fallbackIndex]];
    }
    return [];
  }

  Widget _buildHeaderTeamBlock({
    required String teamName,
    String? imgUrl,
    required List<InningSummaryScore> scores,
  }) {
    return Column(
      children: [
        FlagHelper.buildTeamFlag(
          teamName: teamName,
          imgUrl: imgUrl,
          size: 44,
        ),
        const SizedBox(height: 6),
        Text(
          teamName,
          style: AppTextStyles.titleMedium.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        if (scores.isEmpty)
          Text(
            'Yet to bat',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          )
        else
          ...scores.map(
            (s) => Text(
              '${s.runs}/${s.wickets} (${s.oversText})',
              style: AppTextStyles.scoreMedium.copyWith(
                fontSize: 16,
                color: AppColors.cricketGreenDark,
              ),
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }

  Widget _buildStatusPill(MatchDetailData detail) {
    final isLive = detail.isLive;
    final isEnded = detail.matchEnded;
    final bgColor = isLive
        ? AppColors.liveRedLight
        : isEnded
            ? AppColors.surfaceContainer
            : AppColors.accentGoldLight;
    final fgColor = isLive
        ? AppColors.liveRed
        : isEnded
            ? AppColors.textSecondary
            : const Color(0xFFB78103);
    final label = isLive ? 'LIVE' : (isEnded ? 'RESULT' : 'UPCOMING');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelSmall.copyWith(
          color: fgColor,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  /// Highlight card showing active batters and bowlers for live matches
  Widget _buildCurrentCreaseCard(InningScorecard latestInning) {
    final activeBatters =
        latestInning.batting.where((b) => b.isNotOut).take(2).toList();
    final activeBowler =
        latestInning.bowling.isNotEmpty ? latestInning.bowling.last : null;

    if (activeBatters.isEmpty && activeBowler == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(AppDimensions.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppDimensions.radiusLg,
        border: Border.all(
          color: AppColors.cricketGreen.withValues(alpha: 0.35),
        ),
        boxShadow: [AppTheme.cardShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.liveRed,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'CURRENT BATTERS & BOWLER',
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.cricketGreenDark,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.sm),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: AppDimensions.sm),

          if (activeBatters.isNotEmpty) ...[
            ...activeBatters.map(
              (b) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    const Icon(
                      Icons.sports_cricket,
                      size: 15,
                      color: AppColors.cricketGreen,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${b.name}*',
                        style: AppTextStyles.titleSmall.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '${b.runs} (${b.balls})',
                      style: AppTextStyles.titleSmall.copyWith(
                        color: AppColors.cricketGreenDark,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '4s:${b.fours}  6s:${b.sixes}  SR:${b.strikeRate.toStringAsFixed(1)}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          if (activeBowler != null) ...[
            if (activeBatters.isNotEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 6),
                child: Divider(height: 1, color: AppColors.divider),
              ),
            Row(
              children: [
                const Icon(
                  Icons.sports_baseball_outlined,
                  size: 15,
                  color: AppColors.accentGold,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    activeBowler.name,
                    style: AppTextStyles.titleSmall.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${activeBowler.wickets}/${activeBowler.runs} (${activeBowler.overs} ov)',
                  style: AppTextStyles.titleSmall.copyWith(
                    color: AppColors.cricketGreenDark,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'ECO:${activeBowler.economy.toStringAsFixed(2)}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// Complete Batting + Bowling Scorecard Card for a single inning
  Widget _buildInningScorecardCard(InningScorecard inning) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppDimensions.radiusLg,
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [AppTheme.cardShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Inning title bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    inning.inningTitle,
                    style: AppTextStyles.titleMedium.copyWith(
                      color: AppColors.cricketGreenDark,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (inning.totalRuns != null)
                  Text(
                    '${inning.totalRuns}/${inning.totalWickets ?? 0} (${inning.totalOvers ?? '0'} ov)',
                    style: AppTextStyles.titleMedium.copyWith(
                      color: AppColors.cricketGreenDark,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
              ],
            ),
          ),

          // BATTING SECTION
          if (inning.batting.isNotEmpty) ...[
            _buildTableHeaderRow(
              leading: 'BATTER',
              cols: const ['R', 'B', '4s', '6s', 'SR'],
            ),
            const Divider(height: 1, color: AppColors.divider),
            ...inning.batting.map(_buildBatsmanRow),

            // Extras & Total footer
            if (inning.extrasTotal > 0 || inning.totalRuns != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                color: AppColors.surfaceVariant,
                child: Column(
                  children: [
                    if (inning.extrasTotal > 0)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Extras',
                            style: AppTextStyles.labelMedium.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${inning.extrasTotal} ${inning.extrasDetail}',
                            style: AppTextStyles.labelMedium.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    if (inning.extrasTotal > 0 && inning.totalRuns != null)
                      const SizedBox(height: 6),
                    if (inning.totalRuns != null)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total',
                            style: AppTextStyles.titleSmall.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${inning.totalRuns}/${inning.totalWickets ?? 0} (${inning.totalOvers ?? '0'} Ov${inning.runRate != null ? ', RR: ${inning.runRate}' : ''})',
                            style: AppTextStyles.titleSmall.copyWith(
                              color: AppColors.cricketGreenDark,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
          ],

          // BOWLING SECTION
          if (inning.bowling.isNotEmpty) ...[
            const Divider(height: 1, color: AppColors.borderLight),
            _buildTableHeaderRow(
              leading: 'BOWLER',
              cols: const ['O', 'M', 'R', 'W', 'ECO'],
            ),
            const Divider(height: 1, color: AppColors.divider),
            ...inning.bowling.map(_buildBowlerRow),
          ],
        ],
      ),
    );
  }

  Widget _buildTableHeaderRow({
    required String leading,
    required List<String> cols,
  }) {
    return Container(
      color: AppColors.surfaceVariant,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              leading,
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ),
          _statCell(cols[0], width: 32, isHeader: true),
          _statCell(cols[1], width: 30, isHeader: true),
          _statCell(cols[2], width: 30, isHeader: true),
          _statCell(cols[3], width: 30, isHeader: true),
          _statCell(cols[4], width: 46, isHeader: true),
        ],
      ),
    );
  }

  Widget _buildBatsmanRow(BatsmanScoreEntry b) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        b.name,
                        style: AppTextStyles.titleSmall.copyWith(
                          color: b.isNotOut
                              ? AppColors.cricketGreenDark
                              : AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (b.isNotOut) ...[
                      const SizedBox(width: 4),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: AppColors.cricketGreen,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  b.dismissalText,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: b.isNotOut
                        ? AppColors.cricketGreen
                        : AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight:
                        b.isNotOut ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          _statCell('${b.runs}', width: 32, isBold: true),
          _statCell('${b.balls}', width: 30),
          _statCell('${b.fours}', width: 30),
          _statCell('${b.sixes}', width: 30),
          _statCell(b.strikeRate.toStringAsFixed(1), width: 46),
        ],
      ),
    );
  }

  Widget _buildBowlerRow(BowlerScoreEntry bowler) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              bowler.name,
              style: AppTextStyles.titleSmall.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          _statCell(bowler.overs, width: 32),
          _statCell('${bowler.maidens}', width: 30),
          _statCell('${bowler.runs}', width: 30),
          _statCell(
            '${bowler.wickets}',
            width: 30,
            isBold: true,
            highlight: bowler.wickets > 0,
          ),
          _statCell(bowler.economy.toStringAsFixed(1), width: 46),
        ],
      ),
    );
  }

  Widget _statCell(
    String value, {
    required double width,
    bool isHeader = false,
    bool isBold = false,
    bool highlight = false,
  }) {
    return SizedBox(
      width: width,
      child: Text(
        value,
        textAlign: TextAlign.right,
        style: TextStyle(
          fontSize: isHeader ? 11 : 13,
          fontWeight: isHeader || isBold ? FontWeight.w700 : FontWeight.w500,
          color: highlight
              ? AppColors.cricketGreenDark
              : isHeader
                  ? AppColors.textSecondary
                  : AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildNoScorecardCard(MatchDetailData detail) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppDimensions.radiusLg,
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [AppTheme.cardShadow],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              color: AppColors.surfaceContainer,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.scoreboard_outlined,
              size: 32,
              color: AppColors.cricketGreen,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            detail.matchStarted
                ? 'Detailed Scorecard Not Available Yet'
                : 'Match Not Started Yet',
            style: AppTextStyles.titleMedium.copyWith(
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            _feedNote ??
                (detail.matchStarted
                    ? 'Batsman and bowler stats are not yet published for this match feed.'
                    : 'Scheduled for ${detail.formattedDateTime}. Batting and bowling cards will appear once the match starts.'),
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () => _tabController.animateTo(1),
            icon: const Icon(Icons.info_outline, size: 16),
            label: const Text('View Match Info & Squads'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.cricketGreen,
              side: const BorderSide(color: AppColors.cricketGreen),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // INFO & SQUADS TAB
  // ---------------------------------------------------------------------------
  Widget _buildInfoAndSquadsTab(MatchDetailData detail) {
    // If explicit squads array wasn't returned, derive players from scorecard
    final derivedSquads = detail.squads.isNotEmpty
        ? detail.squads
        : detail.scorecards.map((s) {
            final names = <String>{
              ...s.batting.map((b) => b.name),
            }.toList();
            return TeamSquadInfo(teamName: s.inningTitle, players: names);
          }).where((q) => q.players.isNotEmpty).toList();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Match Info Card
            Container(
              padding: const EdgeInsets.all(AppDimensions.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppDimensions.radiusLg,
                border: Border.all(color: AppColors.borderLight),
                boxShadow: [AppTheme.cardShadow],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MATCH INFORMATION',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _infoRow('Match', detail.name),
                  _infoRow('Format', detail.matchType),
                  _infoRow('Date & Time', detail.formattedDateTime),
                  if (detail.venue.isNotEmpty) _infoRow('Venue', detail.venue),
                  if (detail.formattedToss.isNotEmpty)
                    _infoRow('Toss', detail.formattedToss),
                  _infoRow('Status', detail.status, isLast: true),
                ],
              ),
            ),

            const SizedBox(height: AppDimensions.md),

            // Squads / Players
            if (derivedSquads.isNotEmpty)
              ...derivedSquads.map(
                (squad) => Container(
                  margin: const EdgeInsets.only(bottom: AppDimensions.md),
                  padding: const EdgeInsets.all(AppDimensions.md),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppDimensions.radiusLg,
                    border: Border.all(color: AppColors.borderLight),
                    boxShadow: [AppTheme.cardShadow],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          FlagHelper.buildTeamFlag(
                            teamName: squad.teamName,
                            size: 28,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              squad.teamName,
                              style: AppTextStyles.titleMedium.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            '${squad.players.length} Players',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.cricketGreen,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Divider(height: 1, color: AppColors.divider),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: squad.players.map((player) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainer,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.borderLight),
                            ),
                            child: Text(
                              player,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
