/// CricScore Production — Series Detail & Schedule Screen
/// Displays full tournament/series overview and chronological match schedule.

import 'package:flutter/material.dart';
import 'package:cricscore/core/constants/app_theme.dart';
import 'package:cricscore/core/network/cricapi_service.dart';
import 'package:cricscore/core/utils/flag_helper.dart';
import 'package:cricscore/core/widgets/custom_app_bar.dart';
import 'package:cricscore/core/widgets/empty_state_widget.dart';
import 'package:cricscore/core/widgets/error_widget.dart';
import 'package:cricscore/core/widgets/loading_widget.dart';
import 'package:cricscore/features/matches/match_detail_models.dart';
import 'package:cricscore/features/matches/match_detail_screen.dart';
import 'package:cricscore/features/series/cricket_series_model.dart';

class SeriesDetailScreen extends StatefulWidget {
  final CricketSeries series;
  final CricApiService? apiService;

  const SeriesDetailScreen({
    super.key,
    required this.series,
    this.apiService,
  });

  @override
  State<SeriesDetailScreen> createState() => _SeriesDetailScreenState();
}

class _SeriesDetailScreenState extends State<SeriesDetailScreen> {
  late final CricApiService _apiService;
  late final bool _ownsApiService;

  SeriesDetailData? _detail;
  bool _isLoading = true;
  String? _errorMessage;
  int _selectedFilter = 0; // 0: All, 1: Live, 2: Upcoming, 3: Results

  @override
  void initState() {
    super.initState();
    _ownsApiService = widget.apiService == null;
    _apiService = widget.apiService ?? CricApiService();
    _fetchSeriesSchedule();
  }

  @override
  void dispose() {
    if (_ownsApiService) {
      _apiService.dispose();
    }
    super.dispose();
  }

  Future<void> _fetchSeriesSchedule() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final res = await _apiService.fetchSeriesInfo(widget.series.id);
      if (!mounted) return;

      if (res.isSuccess && res.data != null && res.data!['data'] is Map) {
        final payload = Map<String, dynamic>.from(res.data!['data'] as Map);
        setState(() {
          _detail = SeriesDetailData.fromJson(
            payload,
            fallbackSeries: widget.series,
          );
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = res.error?.message ?? 'Failed to load series schedule';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Error loading schedule: $e';
        _isLoading = false;
      });
    }
  }

  List<SeriesMatchItem> _filteredMatches(List<SeriesMatchItem> all) {
    switch (_selectedFilter) {
      case 1:
        return all.where((m) => m.isLive).toList();
      case 2:
        return all.where((m) => m.isUpcoming).toList();
      case 3:
        return all.where((m) => m.isCompleted).toList();
      default:
        return all;
    }
  }

  @override
  Widget build(BuildContext context) {
    final seriesInfo = _detail?.info ?? widget.series;
    final allMatches = _detail?.matches ?? [];
    final visibleMatches = _filteredMatches(allMatches);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'Series Schedule',
        leading: const CustomBackButton(),
        actions: [
          CustomRefreshButton(onPressed: _fetchSeriesSchedule),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            children: [
              // Series Header Overview
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: _buildSeriesSummaryCard(seriesInfo),
              ),

              // Filter Chips
              if (!_isLoading && _errorMessage == null && allMatches.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: SizedBox(
                    height: 38,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _filterChip('All (${allMatches.length})', 0),
                        const SizedBox(width: 8),
                        _filterChip(
                          'Live (${allMatches.where((m) => m.isLive).length})',
                          1,
                        ),
                        const SizedBox(width: 8),
                        _filterChip(
                          'Upcoming (${allMatches.where((m) => m.isUpcoming).length})',
                          2,
                        ),
                        const SizedBox(width: 8),
                        _filterChip(
                          'Results (${allMatches.where((m) => m.isCompleted).length})',
                          3,
                        ),
                      ],
                    ),
                  ),
                ),

              const Divider(height: 1, color: AppColors.divider),

              // Schedule List
              Expanded(
                child: _isLoading
                    ? const AppLoading(message: 'Loading match schedule...')
                    : _errorMessage != null
                        ? AppGenericError(
                            message: _errorMessage!,
                            onRetry: _fetchSeriesSchedule,
                          )
                        : visibleMatches.isEmpty
                            ? AppEmptyState(
                                icon: Icons.event_busy_outlined,
                                title: 'No Matches Found',
                                subtitle: allMatches.isEmpty
                                    ? 'Schedule fixtures are not published yet for this series.'
                                    : 'No matches match the selected filter.',
                              )
                            : RefreshIndicator(
                                onRefresh: _fetchSeriesSchedule,
                                color: AppColors.cricketGreen,
                                child: ListView.builder(
                                  padding: const EdgeInsets.all(16),
                                  itemCount: visibleMatches.length,
                                  itemBuilder: (context, index) {
                                    return _buildScheduleMatchCard(
                                      visibleMatches[index],
                                      index + 1,
                                    );
                                  },
                                ),
                              ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filterChip(String label, int index) {
    final isSelected = _selectedFilter == index;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _selectedFilter = index),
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

  Widget _buildSeriesSummaryCard(CricketSeries s) {
    final flags = FlagHelper.extractSeriesFlags(s.name);

    return Container(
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
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Text(
                  flags.join(' '),
                  style: const TextStyle(fontSize: 22),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.name,
                      style: AppTextStyles.titleLarge.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.date_range_outlined,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${s.startDate} → ${s.endDate}',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _badgeChip('${s.matches} Total Matches', AppColors.cricketGreen,
                  AppColors.surfaceContainer),
              if (s.t20 > 0)
                _badgeChip('${s.t20} T20', AppColors.cricketGreenDark,
                    AppColors.cricketGreenExtraLight),
              if (s.odi > 0)
                _badgeChip('${s.odi} ODI', const Color(0xFF1B5E20),
                    const Color(0xFFF1F8E9)),
              if (s.test > 0)
                _badgeChip('${s.test} Test', const Color(0xFF827717),
                    const Color(0xFFF9FBE7)),
              if (s.squads > 0)
                _badgeChip('${s.squads} Squads', AppColors.textPrimary,
                    AppColors.surfaceVariant),
            ],
          ),
        ],
      ),
    );
  }

  Widget _badgeChip(String text, Color fg, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: fg.withValues(alpha: 0.2)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: fg,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildScheduleMatchCard(SeriesMatchItem match, int number) {
    final statusColor = match.isLive
        ? AppColors.liveRed
        : match.isCompleted
            ? AppColors.cricketGreenDark
            : const Color(0xFFB78103);
    final statusBg = match.isLive
        ? AppColors.liveRedLight
        : match.isCompleted
            ? AppColors.surfaceContainer
            : AppColors.accentGoldLight;
    final statusLabel =
        match.isLive ? 'LIVE' : (match.isCompleted ? 'RESULT' : 'UPCOMING');

    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.md),
      child: Material(
        color: AppColors.surface,
        borderRadius: AppDimensions.radiusLg,
        child: InkWell(
          borderRadius: AppDimensions.radiusLg,
          onTap: match.id.isEmpty
              ? null
              : () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MatchDetailScreen(
                        matchId: match.id,
                        initialMatchData: match.rawJson,
                      ),
                    ),
                  );
                },
          child: Container(
            padding: const EdgeInsets.all(AppDimensions.md),
            decoration: BoxDecoration(
              borderRadius: AppDimensions.radiusLg,
              border: Border.all(
                color: match.isLive
                    ? AppColors.cricketGreenLight.withValues(alpha: 0.5)
                    : AppColors.borderLight,
                width: match.isLive ? 1.5 : 1,
              ),
              boxShadow: [AppTheme.cardShadow],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top bar: Fixture # + format + status
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '#$number • ${match.matchType}',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.cricketGreenDark,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.schedule,
                            size: 12,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              match.formattedDateTime,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: statusBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        statusLabel,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.w800,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Match Title
                Text(
                  match.name,
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),

                // Teams + Flag + Scores
                Row(
                  children: [
                    Expanded(
                      child: _buildScheduleTeamRow(
                        teamName: match.team1Name,
                        imgUrl: match.team1Img,
                        score: _findScoreForTeam(match.scores, match.team1Name, 0),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        'vs',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Expanded(
                      child: _buildScheduleTeamRow(
                        teamName: match.team2Name,
                        imgUrl: match.team2Img,
                        score: _findScoreForTeam(match.scores, match.team2Name, 1),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),
                const Divider(height: 1, color: AppColors.divider),
                const SizedBox(height: 8),

                // Venue & Status footer
                if (match.venue.isNotEmpty) ...[
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 13,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          match.venue,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                ],

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        match.status,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: match.isLive
                              ? AppColors.liveRed
                              : AppColors.cricketGreenDark,
                          fontWeight: FontWeight.w600,
                        ),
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
    );
  }

  InningSummaryScore? _findScoreForTeam(
    List<InningSummaryScore> scores,
    String teamName,
    int fallbackIndex,
  ) {
    if (scores.isEmpty) return null;
    final lower = teamName.toLowerCase();
    for (final s in scores) {
      if (s.inning.toLowerCase().contains(lower)) {
        return s;
      }
    }
    if (fallbackIndex < scores.length) {
      return scores[fallbackIndex];
    }
    return null;
  }

  Widget _buildScheduleTeamRow({
    required String teamName,
    String? imgUrl,
    InningSummaryScore? score,
  }) {
    return Row(
      children: [
        FlagHelper.buildTeamFlag(
          teamName: teamName,
          imgUrl: imgUrl,
          size: 32,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                teamName,
                style: AppTextStyles.titleSmall.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (score != null)
                Text(
                  '${score.runs}/${score.wickets} (${score.oversText})',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.cricketGreenDark,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
