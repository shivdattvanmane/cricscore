/// CricScore Production — Match Model
/// Data model for local match Firestore documents.

class MatchModel {
  final String matchCode;
  final String title;
  final String team1Name;
  final String team2Name;
  final String team1Flag;
  final String team2Flag;
  final int maxOvers;
  final int currentInning;
  final String status; // ongoing, innings_break, completed
  final int target;
  final String result;
  final String winner;
  final String? createdBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  // Team 1
  final List<String> team1Players;
  final int team1Score;
  final int team1Wickets;
  final int team1Overs;
  final int team1Balls;
  final Map<String, dynamic> team1Extras;
  final List<String> team1RecentBalls;

  // Team 2
  final List<String> team2Players;
  final int team2Score;
  final int team2Wickets;
  final int team2Overs;
  final int team2Balls;
  final Map<String, dynamic> team2Extras;
  final List<String> team2RecentBalls;

  // Commentary
  final List<String> ballByBall;

  MatchModel({
    required this.matchCode,
    required this.title,
    required this.team1Name,
    required this.team2Name,
    required this.team1Flag,
    required this.team2Flag,
    required this.maxOvers,
    required this.currentInning,
    required this.status,
    required this.target,
    required this.result,
    required this.winner,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
    required this.team1Players,
    required this.team1Score,
    required this.team1Wickets,
    required this.team1Overs,
    required this.team1Balls,
    required this.team1Extras,
    required this.team1RecentBalls,
    required this.team2Players,
    required this.team2Score,
    required this.team2Wickets,
    required this.team2Overs,
    required this.team2Balls,
    required this.team2Extras,
    required this.team2RecentBalls,
    required this.ballByBall,
  });

  /// Create from Firestore document
  factory MatchModel.fromFirestore(
    String matchCode,
    Map<String, dynamic> data,
  ) {
    final team1 = Map<String, dynamic>.from(data['team1'] ?? {});
    final team2 = Map<String, dynamic>.from(data['team2'] ?? {});
    final extras1 = Map<String, dynamic>.from(team1['extras'] ?? {});
    final extras2 = Map<String, dynamic>.from(team2['extras'] ?? {});

    return MatchModel(
      matchCode: matchCode,
      title: data['title'] as String? ?? '',
      team1Name: team1['name'] as String? ?? 'Team 1',
      team2Name: team2['name'] as String? ?? 'Team 2',
      team1Flag: team1['flag'] as String? ?? '',
      team2Flag: team2['flag'] as String? ?? '',
      maxOvers: (data['maxOvers'] as num?)?.toInt() ?? 20,
      currentInning: (data['currentInning'] as num?)?.toInt() ?? 1,
      status: data['status'] as String? ?? 'ongoing',
      target: (data['target'] as num?)?.toInt() ?? 0,
      result: data['result'] as String? ?? '',
      winner: data['winner'] as String? ?? '',
      createdBy: data['createdBy'] as String?,
      createdAt: _parseTimestamp(data['createdAt']),
      updatedAt: _parseTimestamp(data['updatedAt']),
      team1Players: List<String>.from(team1['players'] ?? []),
      team1Score: (team1['score'] as num?)?.toInt() ?? 0,
      team1Wickets: (team1['wickets'] as num?)?.toInt() ?? 0,
      team1Overs: (team1['overs'] as num?)?.toInt() ?? 0,
      team1Balls: (team1['balls'] as num?)?.toInt() ?? 0,
      team1Extras: extras1.cast<String, dynamic>(),
      team1RecentBalls: List<String>.from(team1['recentBalls'] ?? []),
      team2Players: List<String>.from(team2['players'] ?? []),
      team2Score: (team2['score'] as num?)?.toInt() ?? 0,
      team2Wickets: (team2['wickets'] as num?)?.toInt() ?? 0,
      team2Overs: (team2['overs'] as num?)?.toInt() ?? 0,
      team2Balls: (team2['balls'] as num?)?.toInt() ?? 0,
      team2Extras: extras2.cast<String, dynamic>(),
      team2RecentBalls: List<String>.from(team2['recentBalls'] ?? []),
      ballByBall: List<String>.from(data['ballByBall'] ?? []),
    );
  }

  /// Convert to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'matchCode': matchCode,
      'title': title,
      'team1Name': team1Name,
      'team2Name': team2Name,
      'team1Flag': team1Flag,
      'team2Flag': team2Flag,
      'maxOvers': maxOvers,
      'currentInning': currentInning,
      'status': status,
      'target': target,
      'result': result,
      'winner': winner,
      'createdBy': createdBy,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'team1': {
        'name': team1Name,
        'flag': team1Flag,
        'players': team1Players,
        'score': team1Score,
        'wickets': team1Wickets,
        'overs': team1Overs,
        'balls': team1Balls,
        'extras': team1Extras,
        'recentBalls': team1RecentBalls,
      },
      'team2': {
        'name': team2Name,
        'flag': team2Flag,
        'players': team2Players,
        'score': team2Score,
        'wickets': team2Wickets,
        'overs': team2Overs,
        'balls': team2Balls,
        'extras': team2Extras,
        'recentBalls': team2RecentBalls,
      },
      'ballByBall': ballByBall,
    };
  }

  /// Copy with modifications
  MatchModel copyWith({
    String? matchCode,
    String? title,
    String? team1Name,
    String? team2Name,
    String? team1Flag,
    String? team2Flag,
    int? maxOvers,
    int? currentInning,
    String? status,
    int? target,
    String? result,
    String? winner,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? team1Players,
    int? team1Score,
    int? team1Wickets,
    int? team1Overs,
    int? team1Balls,
    Map<String, dynamic>? team1Extras,
    List<String>? team1RecentBalls,
    List<String>? team2Players,
    int? team2Score,
    int? team2Wickets,
    int? team2Overs,
    int? team2Balls,
    Map<String, dynamic>? team2Extras,
    List<String>? team2RecentBalls,
    List<String>? ballByBall,
  }) {
    return MatchModel(
      matchCode: matchCode ?? this.matchCode,
      title: title ?? this.title,
      team1Name: team1Name ?? this.team1Name,
      team2Name: team2Name ?? this.team2Name,
      team1Flag: team1Flag ?? this.team1Flag,
      team2Flag: team2Flag ?? this.team2Flag,
      maxOvers: maxOvers ?? this.maxOvers,
      currentInning: currentInning ?? this.currentInning,
      status: status ?? this.status,
      target: target ?? this.target,
      result: result ?? this.result,
      winner: winner ?? this.winner,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      team1Players: team1Players ?? this.team1Players,
      team1Score: team1Score ?? this.team1Score,
      team1Wickets: team1Wickets ?? this.team1Wickets,
      team1Overs: team1Overs ?? this.team1Overs,
      team1Balls: team1Balls ?? this.team1Balls,
      team1Extras: team1Extras ?? this.team1Extras,
      team1RecentBalls: team1RecentBalls ?? this.team1RecentBalls,
      team2Players: team2Players ?? this.team2Players,
      team2Score: team2Score ?? this.team2Score,
      team2Wickets: team2Wickets ?? this.team2Wickets,
      team2Overs: team2Overs ?? this.team2Overs,
      team2Balls: team2Balls ?? this.team2Balls,
      team2Extras: team2Extras ?? this.team2Extras,
      team2RecentBalls: team2RecentBalls ?? this.team2RecentBalls,
      ballByBall: ballByBall ?? this.ballByBall,
    );
  }

  bool get isInning1 => currentInning == 1;
  bool get isCompleted => status == 'completed';
  bool get isInningsBreak => status == 'innings_break';

  /// Active batting team info
  String get battingTeamName => isInning1 ? team1Name : team2Name;
  String get bowlingTeamName => isInning1 ? team2Name : team1Name;

  int get battingScore => isInning1 ? team1Score : team2Score;
  int get battingWickets => isInning1 ? team1Wickets : team2Wickets;
  int get battingOvers => isInning1 ? team1Overs : team2Overs;
  int get battingBalls => isInning1 ? team1Balls : team2Balls;
  List<String> get battingRecentBalls =>
      isInning1 ? team1RecentBalls : team2RecentBalls;

  DateTime? get lastUpdated => updatedAt ?? createdAt;

  static DateTime? _parseTimestamp(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    try {
      return DateTime.parse(value.toString());
    } catch (_) {
      return null;
    }
  }
}

/// Team setup data (before match creation)
class TeamSetup {
  final String name;
  final List<String> players;

  TeamSetup({
    required this.name,
    this.players = const [],
  });

  TeamSetup copyWith({
    String? name,
    List<String>? players,
  }) {
    return TeamSetup(
      name: name ?? this.name,
      players: players ?? this.players,
    );
  }
}

/// Match creation request
class MatchCreationRequest {
  final String team1Name;
  final String team2Name;
  final String matchCode;
  final int maxOvers;
  final TeamSetup team1;
  final TeamSetup team2;

  MatchCreationRequest({
    required this.team1Name,
    required this.team2Name,
    required this.matchCode,
    required this.maxOvers,
    required this.team1,
    required this.team2,
  });
}
