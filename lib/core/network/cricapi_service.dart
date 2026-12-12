/// CricScore Production — CricAPI Service
/// Service for fetching cricket matches, live scorecards, and series schedules from CricAPI.

import 'package:cricscore/core/config/app_config.dart';
import 'package:cricscore/core/network/api_client.dart';

/// CricAPI service client
class CricApiService {
  final ApiClient _client;

  CricApiService({ApiClient? client})
      : _client = client ??
            ApiClient(
              baseUrl: 'https://api.cricapi.com/v1',
            );

  String _resolveMatchApiKey() {
    final matchKey = AppConfig.cricApiMatchKey;
    if (matchKey.isNotEmpty && !matchKey.contains('your_')) {
      return matchKey;
    }
    final seriesKey = AppConfig.cricApiSeriesKey;
    if (seriesKey.isNotEmpty && !seriesKey.contains('your_')) {
      return seriesKey;
    }
    return '';
  }

  String _resolveSeriesApiKey() {
    final seriesKey = AppConfig.cricApiSeriesKey;
    if (seriesKey.isNotEmpty && !seriesKey.contains('your_')) {
      return seriesKey;
    }
    final matchKey = AppConfig.cricApiMatchKey;
    if (matchKey.isNotEmpty && !matchKey.contains('your_')) {
      return matchKey;
    }
    return '';
  }

  /// Validates CricAPI response envelope (handles status == 'failure')
  ApiResult<Map<String, dynamic>> _validateEnvelope(
    ApiResult<Map<String, dynamic>> result,
  ) {
    if (result.isFailure || result.data == null) {
      return result;
    }
    final body = result.data!;
    final status = body['status']?.toString().toLowerCase();
    if (status == 'failure') {
      final reason = body['reason']?.toString() ??
          body['message']?.toString() ??
          'CricAPI request failed';
      return ApiResult.failure(ApiException(message: reason));
    }
    return result;
  }

  /// Fetch current/live matches
  Future<ApiResult<Map<String, dynamic>>> fetchCurrentMatches({
    int offset = 0,
  }) async {
    final apiKey = _resolveMatchApiKey();
    if (apiKey.isEmpty) {
      return ApiResult.failure(ApiException(
        message: 'CricAPI match key not configured',
      ));
    }

    final res = await _client.get(
      '/currentMatches?apikey=$apiKey&offset=$offset',
    );
    return _validateEnvelope(res);
  }

  /// Fetch detailed match info (teams, venue, toss, status)
  Future<ApiResult<Map<String, dynamic>>> fetchMatchInfo(
    String matchId,
  ) async {
    final apiKey = _resolveMatchApiKey();
    if (apiKey.isEmpty) {
      return ApiResult.failure(ApiException(
        message: 'CricAPI match key not configured',
      ));
    }

    final res = await _client.get(
      '/match_info?apikey=$apiKey&id=$matchId',
    );
    return _validateEnvelope(res);
  }

  /// Fetch detailed match scorecard (batting, bowling, extras, squads)
  Future<ApiResult<Map<String, dynamic>>> fetchMatchScorecard(
    String matchId,
  ) async {
    final apiKey = _resolveMatchApiKey();
    if (apiKey.isEmpty) {
      return ApiResult.failure(ApiException(
        message: 'CricAPI match key not configured',
      ));
    }

    final res = await _client.get(
      '/match_scorecard?apikey=$apiKey&id=$matchId',
    );
    return _validateEnvelope(res);
  }

  /// Fetch cricket series list
  Future<ApiResult<Map<String, dynamic>>> fetchSeries({
    int offset = 0,
  }) async {
    final apiKey = _resolveSeriesApiKey();
    if (apiKey.isEmpty) {
      return ApiResult.failure(ApiException(
        message: 'CricAPI series key not configured',
      ));
    }

    final res = await _client.get(
      '/series?apikey=$apiKey&offset=$offset',
    );
    return _validateEnvelope(res);
  }

  /// Fetch detailed series info & complete match schedule (`matchList`)
  Future<ApiResult<Map<String, dynamic>>> fetchSeriesInfo(
    String seriesId,
  ) async {
    final apiKey = _resolveSeriesApiKey();
    if (apiKey.isEmpty) {
      return ApiResult.failure(ApiException(
        message: 'CricAPI series key not configured',
      ));
    }

    final res = await _client.get(
      '/series_info?apikey=$apiKey&id=$seriesId',
    );
    return _validateEnvelope(res);
  }

  void dispose() {
    _client.dispose();
  }
}
