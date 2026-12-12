/// CricScore Production — Match Detail & Scorecard Models
/// Strongly-typed models for CricAPI match_info and match_scorecard responses.

/// Summary score for one inning from CricAPI `score` array
class InningSummaryScore {
  final String inning;
  final int runs;
  final int wickets;
  final String oversText;
  final int overs;
  final int balls;

  const InningSummaryScore({
    required this.inning,
    required this.runs,
    required this.wickets,
    required this.oversText,
    required this.overs,
    required this.balls,
  });

  factory InningSummaryScore.fromJson(Map<String, dynamic> json) {
    final rawOvers = json['o'] ?? 0;
    final parsed = OversParser.parse(rawOvers);
    return InningSummaryScore(
      inning: (json['inning'] ?? 'Innings').toString(),
      runs: _toInt(json['r']),
      wickets: _toInt(json['w']),
      oversText: parsed.display,
      overs: parsed.overs,
      balls: parsed.balls,
    );
  }
}

/// Batsman performance entry in an inning scorecard
class BatsmanScoreEntry {
  final String id;
  final String name;
  final String dismissalText;
  final String dismissalType;
  final bool isNotOut;
  final int runs;
  final int balls;
  final int fours;
  final int sixes;
  final double strikeRate;

  const BatsmanScoreEntry({
    this.id = '',
    required this.name,
    required this.dismissalText,
    this.dismissalType = '',
    required this.isNotOut,
    required this.runs,
    required this.balls,
    required this.fours,
    required this.sixes,
    required this.strikeRate,
  });

  factory BatsmanScoreEntry.fromJson(Map<String, dynamic> json) {
    final batsmanField = json['batsman'];
    String name = 'Unknown Batter';
    String id = (json['pid'] ?? '').toString();

    if (batsmanField is Map) {
      name = (batsmanField['name'] ?? 'Unknown Batter').toString();
      id = (batsmanField['id'] ?? id).toString();
    } else if (batsmanField != null) {
      name = batsmanField.toString();
    }

    final rawDismissalText = (json['dismissal-text'] ??
            json['dismissal-info'] ??
            json['dismissalText'] ??
            '')
        .toString()
        .trim();
    final rawDismissal = (json['dismissal'] ?? '').toString().trim();

    final isNotOut = rawDismissalText.toLowerCase().contains('not out') ||
        rawDismissal.toLowerCase() == 'not out' ||
        (rawDismissalText.isEmpty && rawDismissal.isEmpty);

    final displayDismissal = isNotOut
        ? (rawDismissalText.isNotEmpty ? rawDismissalText : 'not out')
        : rawDismissalText.isNotEmpty
            ? rawDismissalText
            : rawDismissal;

    final runs = _toInt(json['r'] ?? json['R']);
    final balls = _toInt(json['b'] ?? json['B']);
    final fours = _toInt(json['4s'] ?? json['fours']);
    final sixes = _toInt(json['6s'] ?? json['sixes']);
    final parsedSr = _toDouble(json['sr'] ?? json['SR']);
    final sr = parsedSr > 0
        ? parsedSr
        : (balls > 0 ? (runs / balls) * 100.0 : 0.0);

    return BatsmanScoreEntry(
      id: id,
      name: name,
      dismissalText: displayDismissal,
      dismissalType: rawDismissal,
      isNotOut: isNotOut,
      runs: runs,
      balls: balls,
      fours: fours,
      sixes: sixes,
      strikeRate: sr,
    );
  }
}

/// Bowler performance entry in an inning scorecard
class BowlerScoreEntry {
  final String id;
  final String name;
  final String overs;
  final int maidens;
  final int runs;
  final int wickets;
  final double economy;
  final int wides;
  final int noBalls;

  const BowlerScoreEntry({
    this.id = '',
    required this.name,
    required this.overs,
    required this.maidens,
    required this.runs,
    required this.wickets,
    required this.economy,
    this.wides = 0,
    this.noBalls = 0,
  });

  factory BowlerScoreEntry.fromJson(Map<String, dynamic> json) {
    final bowlerField = json['bowler'];
    String name = 'Unknown Bowler';
    String id = (json['pid'] ?? '').toString();

    if (bowlerField is Map) {
      name = (bowlerField['name'] ?? 'Unknown Bowler').toString();
      id = (bowlerField['id'] ?? id).toString();
    } else if (bowlerField != null) {
      name = bowlerField.toString();
    }

    final rawOvers = json['o'] ?? json['O'] ?? 0;
    final oversStr = rawOvers.toString();
    final maidens = _toInt(json['m'] ?? json['M']);
    final runs = _toInt(json['r'] ?? json['R']);
    final wickets = _toInt(json['w'] ?? json['W']);
    final parsedEco = _toDouble(json['eco'] ?? json['ECO']);

    final oversDouble = _toDouble(rawOvers);
    final completeOvers = oversDouble.floor();
    final balls = ((oversDouble - completeOvers) * 10).round();
    final exactOvers = completeOvers + (balls / 6.0);
    final eco = parsedEco > 0
        ? parsedEco
        : (exactOvers > 0 ? runs / exactOvers : 0.0);

    return BowlerScoreEntry(
      id: id,
      name: name,
      overs: oversStr,
      maidens: maidens,
      runs: runs,
      wickets: wickets,
      economy: eco,
      wides: _toInt(json['wd'] ?? json['wides']),
      noBalls: _toInt(json['nb'] ?? json['no-balls']),
    );
  }
}

/// Complete batting & bowling scorecard for a single inning
class InningScorecard {
  final String inningTitle;
  final List<BatsmanScoreEntry> batting;
  final List<BowlerScoreEntry> bowling;
  final int extrasTotal;
  final String extrasDetail;
  final int? totalRuns;
  final int? totalWickets;
  final String? totalOvers;
  final String? runRate;

  const InningScorecard({
    required this.inningTitle,
    required this.batting,
    required this.bowling,
    this.extrasTotal = 0,
    this.extrasDetail = '',
    this.totalRuns,
    this.totalWickets,
    this.totalOvers,
    this.runRate,
  });

  factory InningScorecard.fromScorecardJson(Map<String, dynamic> json) {
    final inningTitle =
        (json['inning'] ?? json['title'] ?? 'Innings').toString();

    final rawBatting = json['batting'] as List<dynamic>? ?? [];
    final batting = rawBatting
        .whereType<Map>()
        .map((e) => BatsmanScoreEntry.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    final rawBowling = json['bowling'] as List<dynamic>? ?? [];
    final bowling = rawBowling
        .whereType<Map>()
        .map((e) => BowlerScoreEntry.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    // Parse extras
    int extrasTotal = 0;
    String extrasDetail = '';
    final extrasMap = json['extras'];
    if (extrasMap is Map) {
      extrasTotal = _toInt(extrasMap['r']);
      final parts = <String>[];
      final b = _toInt(extrasMap['b']);
      final lb = _toInt(extrasMap['lb']);
      final w = _toInt(extrasMap['w']);
      final nb = _toInt(extrasMap['nb']);
      final p = _toInt(extrasMap['p']);
      if (b > 0) parts.add('b $b');
      if (lb > 0) parts.add('lb $lb');
      if (w > 0) parts.add('w $w');
      if (nb > 0) parts.add('nb $nb');
      if (p > 0) parts.add('p $p');
      if (parts.isNotEmpty) {
        extrasDetail = '(${parts.join(', ')})';
      }
    }

    // Parse totals
    int? totalRuns;
    int? totalWickets;
    String? totalOvers;
    String? runRate;
    final totalsMap = json['totals'];
    if (totalsMap is Map) {
      if (totalsMap['R'] != null || totalsMap['r'] != null) {
        totalRuns = _toInt(totalsMap['R'] ?? totalsMap['r']);
      }
      if (totalsMap['W'] != null || totalsMap['w'] != null) {
        totalWickets = _toInt(totalsMap['W'] ?? totalsMap['w']);
      }
      if (totalsMap['O'] != null || totalsMap['o'] != null) {
        totalOvers = (totalsMap['O'] ?? totalsMap['o']).toString();
      }
      if (totalsMap['RR'] != null || totalsMap['rr'] != null) {
        runRate = (totalsMap['RR'] ?? totalsMap['rr']).toString();
      }
    }

    return InningScorecard(
      inningTitle: inningTitle,
      batting: batting,
      bowling: bowling,
      extrasTotal: extrasTotal,
      extrasDetail: extrasDetail,
      totalRuns: totalRuns,
      totalWickets: totalWickets,
      totalOvers: totalOvers,
      runRate: runRate,
    );
  }
}

/// Team squad roster info
class TeamSquadInfo {
  final String teamName;
  final List<String> players;

  const TeamSquadInfo({
    required this.teamName,
    required this.players,
  });
}

/// Complete match detail model combining match_info & match_scorecard
class MatchDetailData {
  final String id;
  final String name;
  final String matchType;
  final String status;
  final String venue;
  final String date;
  final String dateTimeGMT;
  final String tossWinner;
  final String tossChoice;
  final String seriesId;
  final bool matchStarted;
  final bool matchEnded;
  final String team1Name;
  final String team2Name;
  final String? team1Img;
  final String? team2Img;
  final String team1Short;
  final String team2Short;
  final List<InningSummaryScore> inningScores;
  final List<InningScorecard> scorecards;
  final List<TeamSquadInfo> squads;

  const MatchDetailData({
    required this.id,
    required this.name,
    required this.matchType,
    required this.status,
    required this.venue,
    required this.date,
    required this.dateTimeGMT,
    this.tossWinner = '',
    this.tossChoice = '',
    this.seriesId = '',
    required this.matchStarted,
    required this.matchEnded,
    required this.team1Name,
    required this.team2Name,
    this.team1Img,
    this.team2Img,
    required this.team1Short,
    required this.team2Short,
    required this.inningScores,
    required this.scorecards,
    required this.squads,
  });

  bool get isLive => matchStarted && !matchEnded;
  bool get hasScorecard => scorecards.isNotEmpty;

  String get formattedToss {
    if (tossWinner.isEmpty) return '';
    if (tossChoice.isEmpty) return '$tossWinner won the toss';
    return '$tossWinner won the toss & elected to $tossChoice';
  }

  /// Formatted date/time string in local timezone when ISO timestamp is available
  String get formattedDateTime => MatchDateFormatter.format(dateTimeGMT, date);

  factory MatchDetailData.fromJson(
    Map<String, dynamic> json, {
    Map<String, dynamic>? fallbackSummary,
  }) {
    final merged = <String, dynamic>{
      if (fallbackSummary != null) ...fallbackSummary,
      ...json,
    };

    final rawTeams = merged['teams'] as List<dynamic>? ?? [];
    final rawTeamInfo = merged['teamInfo'] as List<dynamic>? ?? [];

    String getTeamName(int idx) {
      if (idx < rawTeamInfo.length && rawTeamInfo[idx] is Map) {
        final n = rawTeamInfo[idx]['name']?.toString();
        if (n != null && n.isNotEmpty) return n;
      }
      if (idx < rawTeams.length) {
        return rawTeams[idx].toString();
      }
      return 'Team ${idx + 1}';
    }

    String? getTeamImg(int idx) {
      if (idx < rawTeamInfo.length && rawTeamInfo[idx] is Map) {
        return rawTeamInfo[idx]['img']?.toString();
      }
      return null;
    }

    String getTeamShort(int idx, String fullName) {
      if (idx < rawTeamInfo.length && rawTeamInfo[idx] is Map) {
        final s = rawTeamInfo[idx]['shortname']?.toString();
        if (s != null && s.isNotEmpty) return s;
      }
      if (fullName.length <= 4) return fullName.toUpperCase();
      return fullName.substring(0, 3).toUpperCase();
    }

    final t1Name = getTeamName(0);
    final t2Name = getTeamName(1);

    // Parse inning summary scores
    final rawScores = merged['score'] as List<dynamic>? ?? [];
    final inningScores = rawScores
        .whereType<Map>()
        .map((e) => InningSummaryScore.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    // Parse CricketData.org `scorecard` array
    final scorecards = <InningScorecard>[];
    final rawScorecard = merged['scorecard'] as List<dynamic>?;
    if (rawScorecard != null && rawScorecard.isNotEmpty) {
      for (final item in rawScorecard) {
        if (item is Map) {
          scorecards.add(
            InningScorecard.fromScorecardJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    } else if (merged['batting'] is List) {
      // Legacy CricAPI v1 shape: top-level `batting` & `bowling` lists
      final rawBatting = merged['batting'] as List<dynamic>;
      final rawBowling = merged['bowling'] as List<dynamic>? ?? [];
      for (int i = 0; i < rawBatting.length; i++) {
        final batObj = rawBatting[i];
        if (batObj is! Map) continue;
        final title = (batObj['title'] ?? 'Inning ${i + 1}').toString();
        final batEntries = _flattenLegacyScores(batObj['scores'])
            .map(BatsmanScoreEntry.fromJson)
            .toList();

        var bowlEntries = <BowlerScoreEntry>[];
        if (i < rawBowling.length && rawBowling[i] is Map) {
          bowlEntries = _flattenLegacyScores(rawBowling[i]['scores'])
              .map(BowlerScoreEntry.fromJson)
              .toList();
        }

        scorecards.add(InningScorecard(
          inningTitle: title,
          batting: batEntries,
          bowling: bowlEntries,
        ));
      }
    }

    // Parse squads (`team` array in match_scorecard)
    final squads = <TeamSquadInfo>[];
    final rawSquads = merged['team'] as List<dynamic>? ?? [];
    for (final t in rawSquads) {
      if (t is Map) {
        final name = (t['name'] ?? 'Team').toString();
        final rawPlayers = t['players'] as List<dynamic>? ?? [];
        final players = rawPlayers.map((p) {
          if (p is Map) return (p['name'] ?? '').toString();
          return p.toString();
        }).where((p) => p.isNotEmpty).toList();
        if (players.isNotEmpty) {
          squads.add(TeamSquadInfo(teamName: name, players: players));
        }
      }
    }

    return MatchDetailData(
      id: (merged['id'] ?? '').toString(),
      name: (merged['name'] ?? '$t1Name vs $t2Name').toString(),
      matchType: (merged['matchType'] ?? 'CRICKET').toString().toUpperCase(),
      status: (merged['status'] ?? 'Status unavailable').toString(),
      venue: (merged['venue'] ?? '').toString(),
      date: (merged['date'] ?? '').toString(),
      dateTimeGMT: (merged['dateTimeGMT'] ?? '').toString(),
      tossWinner: (merged['tossWinner'] ?? '').toString(),
      tossChoice: (merged['tossChoice'] ?? '').toString(),
      seriesId: (merged['series_id'] ?? '').toString(),
      matchStarted: merged['matchStarted'] == true,
      matchEnded: merged['matchEnded'] == true,
      team1Name: t1Name,
      team2Name: t2Name,
      team1Img: getTeamImg(0),
      team2Img: getTeamImg(1),
      team1Short: getTeamShort(0, t1Name),
      team2Short: getTeamShort(1, t2Name),
      inningScores: inningScores,
      scorecards: scorecards,
      squads: squads,
    );
  }

  static List<Map<String, dynamic>> _flattenLegacyScores(dynamic rawScores) {
    if (rawScores is! List) return [];
    final out = <Map<String, dynamic>>[];
    for (final item in rawScores) {
      if (item is Map) {
        out.add(Map<String, dynamic>.from(item));
      } else if (item is List) {
        for (final nested in item) {
          if (nested is Map) {
            out.add(Map<String, dynamic>.from(nested));
          }
        }
      }
    }
    return out;
  }
}

/// Parses cricket overs like `19.4` into overs=19, balls=4
class OversParser {
  final int overs;
  final int balls;
  final String display;

  const OversParser({
    required this.overs,
    required this.balls,
    required this.display,
  });

  static OversParser parse(dynamic rawOvers) {
    if (rawOvers == null) {
      return const OversParser(overs: 0, balls: 0, display: '0.0');
    }
    final str = rawOvers.toString().trim();
    if (str.isEmpty) {
      return const OversParser(overs: 0, balls: 0, display: '0.0');
    }
    if (str.contains('.')) {
      final parts = str.split('.');
      final ov = int.tryParse(parts[0]) ?? 0;
      final b = int.tryParse(parts[1]) ?? 0;
      return OversParser(overs: ov, balls: b, display: '$ov.$b');
    }
    final ov = int.tryParse(str) ?? (double.tryParse(str)?.toInt() ?? 0);
    return OversParser(overs: ov, balls: 0, display: '$ov.0');
  }
}

/// Formats CricAPI GMT timestamps and dates for display
class MatchDateFormatter {
  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static String format(String dateTimeGMT, String fallbackDate) {
    if (dateTimeGMT.isNotEmpty) {
      final normalized =
          dateTimeGMT.endsWith('Z') ? dateTimeGMT : '${dateTimeGMT}Z';
      final parsedUtc = DateTime.tryParse(normalized);
      if (parsedUtc != null) {
        final local = parsedUtc.toLocal();
        final month = _months[local.month - 1];
        final hour12 = local.hour == 0
            ? 12
            : (local.hour > 12 ? local.hour - 12 : local.hour);
        final minute = local.minute.toString().padLeft(2, '0');
        final amPm = local.hour >= 12 ? 'PM' : 'AM';
        return '${local.day} $month ${local.year} • $hour12:$minute $amPm';
      }
    }
    if (fallbackDate.isNotEmpty) {
      final parsed = DateTime.tryParse(fallbackDate);
      if (parsed != null) {
        final month = _months[parsed.month - 1];
        return '${parsed.day} $month ${parsed.year}';
      }
      return fallbackDate;
    }
    return 'Schedule TBD';
  }
}

int _toInt(dynamic val) {
  if (val == null) return 0;
  if (val is int) return val;
  if (val is double) return val.toInt();
  return int.tryParse(val.toString().trim()) ?? 0;
}

double _toDouble(dynamic val) {
  if (val == null) return 0.0;
  if (val is double) return val;
  if (val is int) return val.toDouble();
  return double.tryParse(val.toString().trim()) ?? 0.0;
}

