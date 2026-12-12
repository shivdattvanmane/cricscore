/// CricScore Production — International Matches Screen
/// Live international matches dashboard with search, filters, and categories.

import 'package:flutter/material.dart';
import 'package:cricscore/core/constants/app_theme.dart';
import 'package:cricscore/core/network/api_client.dart';
import 'package:cricscore/core/network/cricapi_service.dart';
import 'package:cricscore/core/widgets/custom_app_bar.dart';
import 'package:cricscore/core/widgets/custom_text_field.dart';
import 'package:cricscore/core/widgets/loading_widget.dart';
import 'package:cricscore/core/widgets/error_widget.dart';
import 'package:cricscore/core/widgets/empty_state_widget.dart';
import 'package:cricscore/core/widgets/match_card.dart';
import 'package:cricscore/features/matches/match_detail_models.dart';
import 'package:cricscore/features/matches/match_detail_screen.dart';

class InternationalMatchesScreen extends StatefulWidget {
  const InternationalMatchesScreen({super.key});

  @override
  State<InternationalMatchesScreen> createState() =>
      _InternationalMatchesScreenState();
}

class _InternationalMatchesScreenState
    extends State<InternationalMatchesScreen> {
  final CricApiService _apiService = CricApiService();
  final ApiClient _apiClient = ApiClient(baseUrl: 'https://api.cricapi.com/v1');

  List<dynamic> _allMatches = [];
  String _searchQuery = '';
  int _selectedCategoryIndex = 0; // 0: All, 1: Live, 2: Upcoming, 3: Results
  bool _isLoading = true;
  String? _errorMessage;

  final List<String> _categories = [
    'All Matches',
    'Live',
    'Upcoming',
    'Results',
  ];

  @override
  void initState() {
    super.initState();
    _fetchMatches();
  }

  @override
  void dispose() {
    _apiService.dispose();
    _apiClient.dispose();
    super.dispose();
  }

  Future<void> _fetchMatches() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _apiService.fetchCurrentMatches(offset: 0);

      if (result.isSuccess && result.data != null) {
        final data = result.data!['data'] as List<dynamic>? ?? [];
        if (mounted) {
          setState(() {
            _allMatches = data;
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _errorMessage = result.error?.message ?? 'Failed to load matches';
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error loading matches: $e';
          _isLoading = false;
        });
      }
    }
  }

  bool _isMatchLive(dynamic match) {
    return match['matchStarted'] == true && match['matchEnded'] != true;
  }

  bool _isMatchUpcoming(dynamic match) {
    final matchStarted = match['matchStarted'] == true;
    final matchEnded = match['matchEnded'] == true;
    final status = match['status']?.toString().toLowerCase() ?? '';
    return (!matchStarted && !matchEnded) ||
        status.contains('yet to') ||
        status.contains('starts');
  }

  bool _isMatchFinished(dynamic match) {
    return match['matchEnded'] == true;
  }

  List<dynamic> get _filteredMatches {
    List<dynamic> list = _allMatches;

    // Filter by category
    if (_selectedCategoryIndex == 1) {
      list = list.where(_isMatchLive).toList();
    } else if (_selectedCategoryIndex == 2) {
      list = list.where(_isMatchUpcoming).toList();
    } else if (_selectedCategoryIndex == 3) {
      list = list.where(_isMatchFinished).toList();
    }

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((match) {
        final name = match['name']?.toString().toLowerCase() ?? '';
        final status = match['status']?.toString().toLowerCase() ?? '';
        final venue = match['venue']?.toString().toLowerCase() ?? '';
        return name.contains(q) || status.contains(q) || venue.contains(q);
      }).toList();
    }

    return list;
  }

  Map<String, dynamic>? _extractTeamInfo(dynamic match, int index) {
    final teamInfo = match['teamInfo'] as List<dynamic>? ?? [];
    if (teamInfo.isNotEmpty && index < teamInfo.length) {
      return teamInfo[index] as Map<String, dynamic>?;
    }
    return null;
  }

  List<dynamic> _extractScores(dynamic match) {
    return match['score'] as List<dynamic>? ?? [];
  }

  String _getTeamName(dynamic match, List<dynamic> rawTeams, int index) {
    final teamInfo = _extractTeamInfo(match, index);
    if (teamInfo != null && teamInfo['name'] != null) {
      return teamInfo['name'].toString();
    }
    if (rawTeams.isNotEmpty && index < rawTeams.length) {
      return rawTeams[index].toString();
    }
    return 'Team ${index + 1}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'CricScore Dashboard',
        actions: [
          CustomRefreshButton(onPressed: _fetchMatches),
        ],
      ),
      body: Column(
        children: [
          // Search & Filter Header
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                // Search bar
                CustomTextField(
                  hintText: 'Search teams, tournaments, or venues...',
                  prefixIcon: Icons.search,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.clear,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                          onPressed: () =>
                              setState(() => _searchQuery = ''),
                        )
                      : null,
                ),
                const SizedBox(height: AppDimensions.md),
                // Category selector chips
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final isSelected = _selectedCategoryIndex == index;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => _selectedCategoryIndex = index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.cricketGreen
                                  : AppColors.surfaceVariant,
                              borderRadius: AppDimensions.radiusFull,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.cricketGreen
                                    : AppColors.borderLight,
                                width: 1,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                _categories[index],
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? AppColors.textOnPrimary
                                      : AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.divider),
          // Matches list or status view
          Expanded(
            child: _isLoading
                ? const AppLoading(message: 'Loading matches...')
                : _errorMessage != null
                    ? AppGenericError(
                        message: _errorMessage!,
                        onRetry: _fetchMatches,
                      )
                    : _filteredMatches.isEmpty
                        ? AppNoMatches(onCreateMatch: null)
                        : RefreshIndicator(
                            onRefresh: _fetchMatches,
                            color: AppColors.cricketGreen,
                            backgroundColor: AppColors.surface,
                            child: ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              itemCount: _filteredMatches.length,
                              itemBuilder: (context, index) {
                                return _buildMatchCard(_filteredMatches[index]);
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatchCard(dynamic match) {
    final isLive = _isMatchLive(match);
    final isEnded = _isMatchFinished(match);
    final matchType = (match['matchType'] ?? 'CRICKET')
        .toString()
        .toUpperCase();
    final statusText = match['status']?.toString() ?? 'In Progress';
    final venue = match['venue']?.toString() ?? '';

    final rawTeams = match['teams'] as List<dynamic>? ?? [];
    final team1Name = _getTeamName(match, rawTeams, 0);
    final team2Name = _getTeamName(match, rawTeams, 1);

    final team1Img = _extractTeamInfo(match, 0)?['img']?.toString();
    final team2Img = _extractTeamInfo(match, 1)?['img']?.toString();

    final scores = _extractScores(match);

    Map<String, dynamic>? findTeamScore(String teamName, int fallbackIdx) {
      final lower = teamName.toLowerCase();
      for (final item in scores) {
        if (item is Map) {
          final inn = (item['inning'] ?? '').toString().toLowerCase();
          if (inn.contains(lower)) {
            return Map<String, dynamic>.from(item);
          }
        }
      }
      if (fallbackIdx < scores.length && scores[fallbackIdx] is Map) {
        return Map<String, dynamic>.from(scores[fallbackIdx] as Map);
      }
      return null;
    }

    final s0 = findTeamScore(team1Name, 0);
    final s1 = findTeamScore(team2Name, 1);

    int? t1ScoreVal, t1WicVal, t1OversVal, t1BallsVal;
    int? t2ScoreVal, t2WicVal, t2OversVal, t2BallsVal;

    if (s0 != null) {
      t1ScoreVal = (s0['r'] as num?)?.toInt();
      t1WicVal = (s0['w'] as num?)?.toInt();
      final ov = OversParser.parse(s0['o']);
      t1OversVal = ov.overs;
      t1BallsVal = ov.balls;
    }
    if (s1 != null) {
      t2ScoreVal = (s1['r'] as num?)?.toInt();
      t2WicVal = (s1['w'] as num?)?.toInt();
      final ov = OversParser.parse(s1['o']);
      t2OversVal = ov.overs;
      t2BallsVal = ov.balls;
    }

    final matchId = match['id']?.toString() ?? indexToString();

    return MatchCard(
      data: MatchCardData(
        id: matchId,
        team1Name: team1Name,
        team2Name: team2Name,
        team1Img: team1Img,
        team2Img: team2Img,
        matchType: matchType,
        status: statusText,
        isLive: isLive,
        isEnded: isEnded,
        team1Score: t1ScoreVal,
        team1Wickets: t1WicVal,
        team1Overs: t1OversVal,
        team1Balls: t1BallsVal,
        team2Score: t2ScoreVal,
        team2Wickets: t2WicVal,
        team2Overs: t2OversVal,
        team2Balls: t2BallsVal,
        venue: venue,
      ),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MatchDetailScreen(
              matchId: matchId,
              initialMatchData: match is Map
                  ? Map<String, dynamic>.from(match)
                  : null,
            ),
          ),
        );
      },
    );
  }

  String indexToString() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }
}
