/// CricScore Production — Series List Screen
/// Cricket series & tours calendar with search and format badges.

import 'package:flutter/material.dart';
import 'package:cricscore/core/constants/app_theme.dart';
import 'package:cricscore/core/network/api_client.dart';
import 'package:cricscore/core/network/cricapi_service.dart';
import 'package:cricscore/core/widgets/custom_app_bar.dart';
import 'package:cricscore/core/widgets/custom_text_field.dart';
import 'package:cricscore/core/widgets/loading_widget.dart';
import 'package:cricscore/core/widgets/error_widget.dart';
import 'package:cricscore/core/widgets/empty_state_widget.dart';
import 'package:cricscore/features/series/cricket_series_model.dart';
import 'package:cricscore/features/series/series_detail_screen.dart';
import 'package:cricscore/core/utils/flag_helper.dart';

class SeriesListScreen extends StatefulWidget {
  const SeriesListScreen({super.key});

  @override
  State<SeriesListScreen> createState() => _SeriesListScreenState();
}

class _SeriesListScreenState extends State<SeriesListScreen> {
  final CricApiService _apiService = CricApiService();
  final ApiClient _apiClient = ApiClient(baseUrl: 'https://api.cricapi.com/v1');

  List<CricketSeries> _allSeries = [];
  List<CricketSeries> _filteredSeries = [];
  String _searchQuery = '';
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadSeries();
  }

  @override
  void dispose() {
    _apiService.dispose();
    _apiClient.dispose();
    super.dispose();
  }

  Future<void> _loadSeries() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _apiService.fetchSeries(offset: 0);

      if (result.isSuccess && result.data != null) {
        final rawList = result.data!['data'] as List<dynamic>? ?? [];
        final series =
            rawList.map((json) => CricketSeries.fromJson(json)).toList();
        if (mounted) {
          setState(() {
            _allSeries = series;
            _filteredSeries = series;
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _errorMessage = result.error?.message ?? 'Failed to load series';
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error loading series: $e';
          _isLoading = false;
        });
      }
    }
  }

  void _searchSeries(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredSeries = _allSeries;
      } else {
        _filteredSeries = _allSeries.where((s) {
          return s.name.toLowerCase().contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'Cricket Series & Tours',
        actions: [
          CustomRefreshButton(onPressed: _loadSeries),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: CustomTextField(
              hintText: 'Search series (e.g. World Cup, IPL, Ashes)...',
              prefixIcon: Icons.search,
              onChanged: _searchSeries,
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(
                        Icons.clear,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: () => _searchSeries(''),
                    )
                  : null,
            ),
          ),
          const Divider(height: 1, color: AppColors.divider),
          // Series list
          Expanded(
            child: _isLoading
                ? const AppLoading(message: 'Loading series...')
                : _errorMessage != null
                    ? AppGenericError(
                        message: _errorMessage!,
                        onRetry: _loadSeries,
                      )
                    : _filteredSeries.isEmpty
                        ? AppNoSeries()
                        : RefreshIndicator(
                            onRefresh: _loadSeries,
                            color: AppColors.cricketGreen,
                            backgroundColor: AppColors.surface,
                            child: ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              itemCount: _filteredSeries.length,
                              itemBuilder: (context, index) {
                                return _buildSeriesCard(_filteredSeries[index]);
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildSeriesCard(CricketSeries s) {
    final flags = FlagHelper.extractSeriesFlags(s.name);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.md),
      child: Material(
        color: AppColors.surface,
        borderRadius: AppDimensions.radiusLg,
        child: InkWell(
          borderRadius: AppDimensions.radiusLg,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SeriesDetailScreen(series: s),
              ),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              borderRadius: AppDimensions.radiusLg,
              border: Border.all(color: AppColors.borderLight, width: 1),
              boxShadow: [AppTheme.cardShadow],
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header: flags + series name
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Flag badge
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
                      const SizedBox(width: AppDimensions.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.name,
                              style: AppTextStyles.titleMedium.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: AppDimensions.xs),
                            Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 13,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    '${s.startDate} → ${s.endDate}',
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: AppColors.cricketGreen,
                        size: 22,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.md),
                  const Divider(height: 1, color: AppColors.divider),
                  const SizedBox(height: AppDimensions.sm),
                  // Format badges + matches count
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Matches count + schedule hint
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.sports_cricket,
                              size: 13,
                              color: AppColors.cricketGreen,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${s.matches} Matches • Schedule',
                              style: AppTextStyles.labelSmall.copyWith(
                                color: AppColors.cricketGreen,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Format badges
                      Flexible(
                        child: Wrap(
                          spacing: AppDimensions.xs,
                          runSpacing: 4,
                          alignment: WrapAlignment.end,
                          children: [
                            if (s.t20 > 0)
                              _formatBadge(
                                'T20 (${s.t20})',
                                AppColors.cricketGreen,
                                AppColors.cricketGreenExtraLight,
                              ),
                            if (s.odi > 0)
                              _formatBadge(
                                'ODI (${s.odi})',
                                const Color(0xFF1B5E20),
                                const Color(0xFFF1F8E9),
                              ),
                            if (s.test > 0)
                              _formatBadge(
                                'Test (${s.test})',
                                const Color(0xFF827717),
                                const Color(0xFFF9FBE7),
                              ),
                            if (s.squads > 0)
                              _formatBadge(
                                'Squads (${s.squads})',
                                AppColors.textPrimary,
                                AppColors.surfaceVariant,
                              ),
                          ],
                        ),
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

  Widget _formatBadge(String label, Color textColor, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: textColor.withValues(alpha: 0.25),
          width: 0.8,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
      ),
    );
  }
}
