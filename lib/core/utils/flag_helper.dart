/// CricScore Production — Flag Helper
/// Country flag emojis with exact matching (no false positives).

import 'package:flutter/material.dart';
import 'package:cricscore/core/constants/app_theme.dart';

class FlagHelper {
  /// Exact country flag mapping (lowercase key -> emoji)
  static const Map<String, String> _countryFlags = {
    'india': '🇮🇳',
    'australia': '🇦🇺',
    'england': '🏴󠁧󠁢󠁥󠁮󠁧󠁿',
    'pakistan': '🇵🇰',
    'south africa': '🇿🇦',
    'new zealand': '🇳🇿',
    'west indies': '🏆',
    'sri lanka': '🇱🇰',
    'bangladesh': '🇧🇩',
    'afghanistan': '🇦🇫',
    'uganda': '🇺🇬',
    'united states': '🇺🇸',
    'zimbabwe': '🇿🇼',
    'ireland': '🇮🇪',
    'scotland': '🏴󠁧󠁢󠁳󠁣󠁴󠁿',
    'netherlands': '🇳🇱',
    'namibia': '🇳🇦',
    'nepal': '🇳🇵',
    'united arab emirates': '🇦🇪',
    'oman': '🇴🇲',
    'canada': '🇨🇦',
    'kenya': '🇰🇪',
    'papua new guinea': '🇵🇬',
    'italy': '🇮🇹',
    'singapore': '🇸🇬',
    'hong kong': '🇭🇰',
    'kuwait': '🇰🇼',
    'qatar': '🇶🇦',
  };

  /// Short-name aliases (exact match only)
  static const Map<String, String> _shortNameAliases = {
    'ind': '🇮🇳',
    'aus': '🇦🇺',
    'eng': '🏴󠁧󠁢󠁥󠁮󠁧󠁿',
    'pak': '🇵🇰',
    'sa': '🇿🇦',
    'rsa': '🇿🇦',
    'nz': '🇳🇿',
    'wi': '🏆',
    'sl': '🇱🇰',
    'ban': '🇧🇩',
    'afg': '🇦🇫',
    'uga': '🇺🇬',
    'usa': '🇺🇸',
    'zim': '🇿🇼',
    'ire': '🇮🇪',
    'scot': '🏴󠁧󠁢󠁳󠁣󠁴󠁿',
    'ned': '🇳🇱',
    'nam': '🇳🇦',
    'nep': '🇳🇵',
    'uae': '🇦🇪',
    'can': '🇨🇦',
    'png': '🇵🇬',
  };

  /// Default fallback emoji
  static const String _fallback = '🏏';

  /// Returns flag emoji for a given team name (exact/alias matching)
  static String getFlagEmoji(String teamName) {
    final lower = teamName.trim().toLowerCase();

    // Exact match on full country name
    if (_countryFlags.containsKey(lower)) {
      return _countryFlags[lower]!;
    }

    // Exact match on short alias
    if (_shortNameAliases.containsKey(lower)) {
      return _shortNameAliases[lower]!;
    }

    // Word-boundary check: only match if the key appears as a whole word
    for (final entry in _countryFlags.entries) {
      final key = entry.key;
      if (_containsWord(lower, key)) {
        return entry.value;
      }
    }

    // Short name word boundary
    for (final entry in _shortNameAliases.entries) {
      final key = entry.key;
      if (_containsWord(lower, key)) {
        return entry.value;
      }
    }

    return _fallback;
  }

  /// Checks if [key] appears as a whole word in [text]
  static bool _containsWord(String text, String key) {
    final regex = RegExp(r'\b' + RegExp.escape(key) + r'\b', caseSensitive: false);
    return regex.hasMatch(text);
  }

  /// Extracts multiple flags from a series title (e.g. "India tour of Australia")
  static List<String> extractSeriesFlags(String seriesName) {
    final lower = seriesName.toLowerCase();
    final List<String> foundFlags = [];

    // Tournament indicators
    if (lower.contains('world cup') ||
        lower.contains('trophy') ||
        lower.contains('icc')) {
      foundFlags.add('🏆');
    }
    if (lower.contains('ipl') || lower.contains('indian premier league')) {
      foundFlags.add('🇮🇳');
    }
    if (lower.contains('bbl') || lower.contains('big bash')) {
      foundFlags.add('🇦🇺');
    }
    if (lower.contains('psl')) {
      foundFlags.add('🇵🇰');
    }
    if (lower.contains('cpl')) {
      foundFlags.add('🏆');
    }

    // Country flags (word-boundary, longer keys first to avoid partial matches)
    final sortedKeys = _countryFlags.keys.toList()
      ..sort((a, b) => b.length.compareTo(a.length));

    for (final key in sortedKeys) {
      if (key.length > 2 && _containsWord(lower, key)) {
        final flag = _countryFlags[key];
        if (flag != null && !foundFlags.contains(flag)) {
          foundFlags.add(flag);
        }
      }
    }

    if (foundFlags.isEmpty) {
      foundFlags.add(_fallback);
    }
    return foundFlags;
  }

  /// Builds a flag avatar widget with image URL and fallback to flag emoji
  static Widget buildTeamFlag({
    required String teamName,
    String? imgUrl,
    double size = 42,
    double borderWidth = 1.5,
  }) {
    final emoji = getFlagEmoji(teamName);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.surfaceVariant,
        border: Border.all(
          color: AppColors.borderLight,
          width: borderWidth,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipOval(
        child: (imgUrl != null && imgUrl.isNotEmpty)
            ? Image.network(
                imgUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    _emojiCenter(emoji, size),
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return _emojiCenter(emoji, size);
                },
              )
            : _emojiCenter(emoji, size),
      ),
    );
  }

  static Widget _emojiCenter(String emoji, double size) {
    return Center(
      child: Text(
        emoji,
        style: TextStyle(fontSize: size * 0.5),
      ),
    );
  }
}
