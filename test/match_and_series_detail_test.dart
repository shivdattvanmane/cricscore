import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cricscore/core/constants/app_theme.dart';
import 'package:cricscore/core/network/api_client.dart';
import 'package:cricscore/core/network/cricapi_service.dart';
import 'package:cricscore/features/matches/match_detail_models.dart';
import 'package:cricscore/features/matches/match_detail_screen.dart';
import 'package:cricscore/features/series/cricket_series_model.dart';
import 'package:cricscore/features/series/series_detail_screen.dart';

class _FakeCricApiService extends CricApiService {
  final Map<String, dynamic>? matchScorecardResponse;
  final Map<String, dynamic>? matchInfoResponse;
  final Map<String, dynamic>? seriesInfoResponse;

  _FakeCricApiService({
    this.matchScorecardResponse,
    this.seriesInfoResponse,
  }) : matchInfoResponse = null;

  @override
  Future<ApiResult<Map<String, dynamic>>> fetchMatchScorecard(
    String matchId,
  ) async {
    if (matchScorecardResponse != null) {
      return ApiResult.success(matchScorecardResponse!);
    }
    return ApiResult.failure(ApiException(message: 'Not found'));
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> fetchMatchInfo(
    String matchId,
  ) async {
    if (matchInfoResponse != null) {
      return ApiResult.success(matchInfoResponse!);
    }
    return ApiResult.failure(ApiException(message: 'Not found'));
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> fetchSeriesInfo(
    String seriesId,
  ) async {
    if (seriesInfoResponse != null) {
      return ApiResult.success(seriesInfoResponse!);
    }
    return ApiResult.failure(ApiException(message: 'Not found'));
  }
}

void main() {
  group('OversParser', () {
    test('parses fractional overs accurately', () {
      final parsed = OversParser.parse(19.4);
      expect(parsed.overs, 19);
      expect(parsed.balls, 4);
      expect(parsed.display, '19.4');
    });

    test('parses whole overs accurately', () {
      final parsed = OversParser.parse(20);
      expect(parsed.overs, 20);
      expect(parsed.balls, 0);
      expect(parsed.display, '20.0');
    });
  });

  group('MatchDetailData', () {
    test('parses CricketData scorecard with batsman and bowler stats', () {
      final data = MatchDetailData.fromJson({
        'id': 'm1',
        'name': 'India vs Australia, 1st T20I',
        'matchType': 't20',
        'status': 'India need 12 runs in 6 balls',
        'venue': 'Wankhede Stadium, Mumbai',
        'date': '2026-10-24',
        'dateTimeGMT': '2026-10-24T14:00:00',
        'tossWinner': 'India',
        'tossChoice': 'bat',
        'matchStarted': true,
        'matchEnded': false,
        'teams': ['India', 'Australia'],
        'score': [
          {'r': 188, 'w': 4, 'o': 19.4, 'inning': 'India Inning 1'},
        ],
        'scorecard': [
          {
            'inning': 'India Inning 1',
            'batting': [
              {
                'batsman': {'id': 'p1', 'name': 'Rohit Sharma'},
                'dismissal': 'caught',
                'dismissal-text': 'c Smith b Starc',
                'r': 64,
                'b': 36,
                '4s': 7,
                '6s': 3,
                'sr': 177.78,
              },
              {
                'batsman': {'id': 'p2', 'name': 'Virat Kohli'},
                'dismissal': 'not out',
                'dismissal-text': 'not out',
                'r': 82,
                'b': 51,
                '4s': 6,
                '6s': 4,
                'sr': 160.78,
              },
            ],
            'bowling': [
              {
                'bowler': {'id': 'b1', 'name': 'Mitchell Starc'},
                'o': 4,
                'm': 0,
                'r': 38,
                'w': 2,
                'eco': 9.5,
              },
            ],
            'extras': {'r': 9, 'w': 6, 'lb': 3},
            'totals': {'R': 188, 'W': 4, 'O': 19.4, 'RR': 9.56},
          },
        ],
      });

      expect(data.isLive, true);
      expect(data.hasScorecard, true);
      expect(data.scorecards.length, 1);
      expect(data.scorecards.first.batting.length, 2);
      expect(data.scorecards.first.batting[0].name, 'Rohit Sharma');
      expect(data.scorecards.first.batting[0].isNotOut, false);
      expect(data.scorecards.first.batting[1].name, 'Virat Kohli');
      expect(data.scorecards.first.batting[1].isNotOut, true);
      expect(data.scorecards.first.bowling.first.name, 'Mitchell Starc');
      expect(data.scorecards.first.bowling.first.wickets, 2);
      expect(data.formattedToss, 'India won the toss & elected to bat');
    });
  });

  group('SeriesDetailData', () {
    test('parses series_info and sorts matchList chronologically', () {
      final fallback = CricketSeries(
        id: 's1',
        name: 'India vs Australia 2026',
        startDate: '2026-10-24',
        endDate: '2026-11-05',
        odi: 0,
        t20: 3,
        test: 0,
        squads: 2,
        matches: 3,
      );

      final detail = SeriesDetailData.fromJson(
        {
          'info': {
            'id': 's1',
            'name': 'India vs Australia 2026',
            'startDate': '2026-10-24',
            'endDate': '2026-11-05',
            't20i': 3,
            'odi': 0,
            'test': 0,
            'squads': 2,
            'matches': 3,
          },
          'matchList': [
            {
              'id': 'm2',
              'name': 'India vs Australia, 2nd T20I',
              'matchType': 't20',
              'status': 'Match not started',
              'venue': 'MCG, Melbourne',
              'date': '2026-10-27',
              'dateTimeGMT': '2026-10-27T08:30:00',
              'teams': ['India', 'Australia'],
            },
            {
              'id': 'm1',
              'name': 'India vs Australia, 1st T20I',
              'matchType': 't20',
              'status': 'India won by 5 wickets',
              'venue': 'SCG, Sydney',
              'date': '2026-10-24',
              'dateTimeGMT': '2026-10-24T08:30:00',
              'teams': ['India', 'Australia'],
              'matchStarted': true,
              'matchEnded': true,
            },
          ],
        },
        fallbackSeries: fallback,
      );

      expect(detail.info.t20, 3);
      expect(detail.matches.length, 2);
      expect(detail.matches[0].id, 'm1');
      expect(detail.matches[1].id, 'm2');
      expect(detail.matches[0].isCompleted, true);
      expect(detail.matches[1].isUpcoming, true);
    });
  });

  group('Detail Screen Widgets', () {
    testWidgets('MatchDetailScreen displays batsman and bowler names',
        (WidgetTester tester) async {
      final fakeApi = _FakeCricApiService(
        matchScorecardResponse: {
          'status': 'success',
          'data': {
            'id': 'm1',
            'name': 'India vs Australia, 1st T20I',
            'matchType': 't20',
            'status': 'India need 10 runs',
            'venue': 'Mumbai',
            'matchStarted': true,
            'matchEnded': false,
            'teams': ['India', 'Australia'],
            'score': [
              {'r': 175, 'w': 3, 'o': 18.2, 'inning': 'India Inning 1'},
            ],
            'scorecard': [
              {
                'inning': 'India Inning 1',
                'batting': [
                  {
                    'batsman': {'name': 'Suryakumar Yadav'},
                    'dismissal-text': 'not out',
                    'r': 71,
                    'b': 34,
                    '4s': 6,
                    '6s': 5,
                    'sr': 208.8,
                  },
                ],
                'bowling': [
                  {
                    'bowler': {'name': 'Adam Zampa'},
                    'o': 4,
                    'm': 0,
                    'r': 32,
                    'w': 2,
                    'eco': 8.0,
                  },
                ],
              },
            ],
          },
        },
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: MatchDetailScreen(matchId: 'm1', apiService: fakeApi),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('CURRENT BATTERS & BOWLER'), findsOneWidget);
      expect(find.text('Suryakumar Yadav'), findsOneWidget);
      expect(find.text('Adam Zampa'), findsWidgets);
    });

    testWidgets('SeriesDetailScreen displays chronological match schedule',
        (WidgetTester tester) async {
      final series = CricketSeries(
        id: 's1',
        name: 'Border-Gavaskar Trophy 2026',
        startDate: '2026-11-20',
        endDate: '2026-12-30',
        odi: 0,
        t20: 0,
        test: 2,
        squads: 2,
        matches: 2,
      );

      final fakeApi = _FakeCricApiService(
        seriesInfoResponse: {
          'status': 'success',
          'data': {
            'info': series.toJson(),
            'matchList': [
              {
                'id': 'test1',
                'name': 'Australia vs India, 1st Test',
                'matchType': 'test',
                'status': 'Match not started',
                'venue': 'Perth Stadium, Perth',
                'date': '2026-11-22',
                'dateTimeGMT': '2026-11-22T02:20:00',
                'teams': ['Australia', 'India'],
              },
            ],
          },
        },
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: SeriesDetailScreen(series: series, apiService: fakeApi),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Series Schedule'), findsOneWidget);
      expect(find.text('Australia vs India, 1st Test'), findsOneWidget);
      expect(find.text('Perth Stadium, Perth'), findsOneWidget);
    });
  });
}

