/// CricScore Production — CricketSeries Model Tests

import 'package:flutter_test/flutter_test.dart';
import 'package:cricscore/features/series/cricket_series_model.dart';

void main() {
  group('CricketSeries.fromJson', () {
    test('parses valid JSON correctly', () {
      final json = {
        'id': '123',
        'name': 'India tour of Australia',
        'startDate': '2024-01-01',
        'endDate': '2024-02-01',
        'odi': 3,
        't20': 5,
        'test': 2,
        'squads': 2,
        'matches': 10,
      };
      final series = CricketSeries.fromJson(json);
      expect(series.id, '123');
      expect(series.name, 'India tour of Australia');
      expect(series.t20, 5);
      expect(series.odi, 3);
      expect(series.test, 2);
      expect(series.matches, 10);
    });

    test('handles null values gracefully', () {
      final json = {
        'id': null,
        'name': null,
        'startDate': null,
        'endDate': null,
        'odi': null,
        't20': null,
        'test': null,
        'squads': null,
        'matches': null,
      };
      final series = CricketSeries.fromJson(json);
      expect(series.id, '');
      expect(series.name, 'Unknown Series');
      expect(series.t20, 0);
      expect(series.matches, 0);
    });

    test('parses string numbers as int', () {
      final json = {
        'id': '1',
        'name': 'Test',
        'startDate': '',
        'endDate': '',
        'odi': '3',
        't20': '5',
        'test': '2',
        'squads': '1',
        'matches': '10',
      };
      final series = CricketSeries.fromJson(json);
      expect(series.odi, 3);
      expect(series.t20, 5);
    });
  });

  group('CricketSeries.primaryFormat', () {
    test('returns T20 when t20 > 0', () {
      final series = CricketSeries(
        id: '1', name: 'Test', startDate: '', endDate: '',
        odi: 0, t20: 5, test: 0, squads: 0, matches: 5,
      );
      expect(series.primaryFormat, 'T20');
    });

    test('returns ODI when t20=0 and odi > 0', () {
      final series = CricketSeries(
        id: '1', name: 'Test', startDate: '', endDate: '',
        odi: 3, t20: 0, test: 0, squads: 0, matches: 3,
      );
      expect(series.primaryFormat, 'ODI');
    });

    test('returns Other when no formats', () {
      final series = CricketSeries(
        id: '1', name: 'Test', startDate: '', endDate: '',
        odi: 0, t20: 0, test: 0, squads: 0, matches: 0,
      );
      expect(series.primaryFormat, 'Other');
    });
  });
}
