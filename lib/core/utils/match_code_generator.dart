/// CricScore Production — Match Code Generator
/// Generates unique 6-digit match codes without circular dependencies.

import 'dart:math';

import 'package:cricscore/core/constants/app_match_constants.dart';

/// Set of already-generated codes (in-memory, resets on app restart)
final Set<String> _generatedCodes = {};

/// Generates a unique 6-digit numeric match code.
String generateMatchCode({
  int length = AppMatchConstants.matchCodeLength,
  int maxAttempts = 1000,
}) {
  final random = Random.secure();
  for (int attempt = 0; attempt < maxAttempts; attempt++) {
    final min = pow(10, length - 1).toInt();
    final max = pow(10, length).toInt() - 1;
    final code = random.nextInt(max - min + 1) + min;
    final codeStr = code.toString().padLeft(length, '0');
    if (!_generatedCodes.contains(codeStr)) {
      _generatedCodes.add(codeStr);
      return codeStr;
    }
  }
  throw StateError('Unable to generate unique match code after $maxAttempts attempts');
}

/// Clears all generated codes (useful for testing)
void clearGeneratedCodes() {
  _generatedCodes.clear();
}

/// Returns count of generated codes (for debugging)
int get generatedCodeCount => _generatedCodes.length;