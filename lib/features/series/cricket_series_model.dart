import 'package:cricscore/features/matches/match_detail_models.dart';

/// CricScore Production — Series Model
/// Model for cricket series & tour data from CricAPI.

class CricketSeries {
  final String id;
  final String name;
  final String startDate;
  final String endDate;
  final int odi;
  final int t20;
  final int test;
  final int squads;
  final int matches;

  CricketSeries({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.odi,
    required this.t20,
    required this.test,
    required this.squads,
    required this.matches,
  });

  /// Create from CricAPI JSON
  factory CricketSeries.fromJson(Map<String, dynamic> json) {
    return CricketSeries(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Unknown Series').toString(),
      startDate: (json['startDate'] ?? '').toString(),
      endDate: (json['endDate'] ?? '').toString(),
      odi: _parseInt(json['odi']),
      t20: _parseInt(json['t20'] ?? json['t20i']),
      test: _parseInt(json['test']),
      squads: _parseInt(json['squads']),
      matches: _parseInt(json['matches']),
    );
  }

  /// Parse int from dynamic (handles int, String, double)
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  /// Convert to JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'startDate': startDate,
      'endDate': endDate,
      'odi': odi,
      't20': t20,
      'test': test,
      'squads': squads,
      'matches': matches,
    };
  }

  /// Copy with modifications
  CricketSeries copyWith({
    String? id,
    String? name,
    String? startDate,
    String? endDate,
    int? odi,
    int? t20,
    int? test,
    int? squads,
    int? matches,
  }) {
    return CricketSeries(
      id: id ?? this.id,
      name: name ?? this.name,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      odi: odi ?? this.odi,
      t20: t20 ?? this.t20,
      test: test ?? this.test,
      squads: squads ?? this.squads,
      matches: matches ?? this.matches,
    );
  }

  /// Primary format of the series
  String get primaryFormat {
    if (t20 > 0) return 'T20';
    if (odi > 0) return 'ODI';
    if (test > 0) return 'Test';
    return 'Other';
  }

  /// Total format count
  int get totalFormats {
    int count = 0;
    if (t20 > 0) count++;
    if (odi > 0) count++;
    if (test > 0) count++;
    if (squads > 0) count++;
    return count;
  }

  @override
  String toString() {
    return 'CricketSeries(id: $id, name: $name, matches: $matches)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CricketSeries && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

/// Individual scheduled match within a cricket series (`series_info.matchList`)
class SeriesMatchItem {
  final String id;
  final String name;
  final String matchType;
  final String status;
  final String venue;
  final String date;
  final String dateTimeGMT;
  final String team1Name;
  final String team2Name;
  final String? team1Img;
  final String? team2Img;
  final bool matchStarted;
  final bool matchEnded;
  final List<InningSummaryScore> scores;
  final Map<String, dynamic> rawJson;

  const SeriesMatchItem({
    required this.id,
    required this.name,
    required this.matchType,
    required this.status,
    required this.venue,
    required this.date,
    required this.dateTimeGMT,
    required this.team1Name,
    required this.team2Name,
    this.team1Img,
    this.team2Img,
    required this.matchStarted,
    required this.matchEnded,
    required this.scores,
    required this.rawJson,
  });

  bool get isLive => matchStarted && !matchEnded;
  bool get isCompleted => matchEnded;
  bool get isUpcoming => !matchStarted && !matchEnded;

  String get formattedDateTime => MatchDateFormatter.format(dateTimeGMT, date);

  DateTime? get sortableDate {
    if (dateTimeGMT.isNotEmpty) {
      final normalized =
          dateTimeGMT.endsWith('Z') ? dateTimeGMT : '${dateTimeGMT}Z';
      final parsed = DateTime.tryParse(normalized);
      if (parsed != null) return parsed;
    }
    if (date.isNotEmpty) {
      return DateTime.tryParse(date);
    }
    return null;
  }

  factory SeriesMatchItem.fromJson(Map<String, dynamic> json) {
    final rawTeams = json['teams'] as List<dynamic>? ?? [];
    final rawTeamInfo = json['teamInfo'] as List<dynamic>? ?? [];

    String getTeamName(int idx) {
      if (idx < rawTeamInfo.length && rawTeamInfo[idx] is Map) {
        final n = rawTeamInfo[idx]['name']?.toString();
        if (n != null && n.isNotEmpty) return n;
      }
      if (idx < rawTeams.length) {
        return rawTeams[idx].toString();
      }
      return 'TBD';
    }

    String? getTeamImg(int idx) {
      if (idx < rawTeamInfo.length && rawTeamInfo[idx] is Map) {
        return rawTeamInfo[idx]['img']?.toString();
      }
      return null;
    }

    final rawScores = json['score'] as List<dynamic>? ?? [];
    final scores = rawScores
        .whereType<Map>()
        .map((e) => InningSummaryScore.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    final statusStr = (json['status'] ?? 'Scheduled').toString();
    final lowerStatus = statusStr.toLowerCase();
    final started = json['matchStarted'] == true ||
        scores.isNotEmpty ||
        lowerStatus.contains('won') ||
        lowerStatus.contains('opt to') ||
        lowerStatus.contains('need');
    final ended = json['matchEnded'] == true ||
        lowerStatus.contains('won by') ||
        lowerStatus.contains('match tied') ||
        lowerStatus.contains('no result') ||
        lowerStatus.contains('abandoned');

    return SeriesMatchItem(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Match').toString(),
      matchType: (json['matchType'] ?? 'CRICKET').toString().toUpperCase(),
      status: statusStr,
      venue: (json['venue'] ?? '').toString(),
      date: (json['date'] ?? '').toString(),
      dateTimeGMT: (json['dateTimeGMT'] ?? '').toString(),
      team1Name: getTeamName(0),
      team2Name: getTeamName(1),
      team1Img: getTeamImg(0),
      team2Img: getTeamImg(1),
      matchStarted: started,
      matchEnded: ended,
      scores: scores,
      rawJson: Map<String, dynamic>.from(json),
    );
  }
}

/// Complete series detail combining `info` and chronological `matchList`
class SeriesDetailData {
  final CricketSeries info;
  final List<SeriesMatchItem> matches;

  const SeriesDetailData({
    required this.info,
    required this.matches,
  });

  factory SeriesDetailData.fromJson(
    Map<String, dynamic> json, {
    required CricketSeries fallbackSeries,
  }) {
    final infoMap = json['info'];
    final info = infoMap is Map
        ? CricketSeries.fromJson(Map<String, dynamic>.from(infoMap))
        : fallbackSeries;

    final rawList = json['matchList'] as List<dynamic>? ?? [];
    final matches = rawList
        .whereType<Map>()
        .map((e) => SeriesMatchItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    matches.sort((a, b) {
      final da = a.sortableDate;
      final db = b.sortableDate;
      if (da == null && db == null) return 0;
      if (da == null) return 1;
      if (db == null) return -1;
      return da.compareTo(db);
    });

    return SeriesDetailData(info: info, matches: matches);
  }
}
