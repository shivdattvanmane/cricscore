/// CricScore Production — App Match Constants
/// Re-exports match-related constants to avoid circular imports.

abstract class AppMatchConstants {
  static const int matchCodeLength = 6;
  static const int maxPlayersPerTeam = 11;
  static const List<int> availableOvers = [2, 5, 10, 20, 50];
}
