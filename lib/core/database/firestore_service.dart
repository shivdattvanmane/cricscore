/// CricScore Production — Firestore Service
/// All Firestore operations with authentication checks.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Firestore collection paths
class FirestorePaths {
  static const String matches = 'matches';
  static const String users = 'users';

  static String matchDocument(String matchCode) => '$matches/$matchCode';
}

/// Result wrapper for Firestore operations
class FirestoreResult<T> {
  final T? data;
  final String? error;

  const FirestoreResult._({this.data, this.error});

  factory FirestoreResult.success(T data) => FirestoreResult._(data: data);
  factory FirestoreResult.failure(String error) => FirestoreResult._(error: error);

  bool get isSuccess => error == null;
  bool get isFailure => error != null;
}

/// Firestore service with auth integration
class FirestoreService {
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  FirebaseAuth get _auth => FirebaseAuth.instance;

  /// Get current authenticated user ID
  String? get currentUserId => _auth.currentUser?.uid;

  /// Check if user is authenticated
  bool get isAuthenticated => _auth.currentUser != null;

  /// Stream of auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Ensure user is signed in (anonymously if not already authenticated)
  Future<User?> ensureAuthenticated() async {
    if (_auth.currentUser != null) {
      return _auth.currentUser;
    }
    try {
      final credential = await _auth.signInAnonymously();
      return credential.user;
    } catch (e) {
      debugPrint('Anonymous auth warning: $e');
      return null;
    }
  }

  /// Sign in anonymously (for spectator/guest access)
  Future<UserCredential> signInAnonymously() async {
    return await _auth.signInAnonymously();
  }

  /// Sign in with email and password
  Future<UserCredential> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// Register with email and password
  Future<UserCredential> registerWithEmailPassword({
    required String email,
    required String password,
  }) async {
    return await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Create a new match document
  Future<FirestoreResult<void>> createMatch({
    required String matchCode,
    required String team1Name,
    required String team2Name,
    required int maxOvers,
    required List<String> team1Players,
    required List<String> team2Players,
  }) async {
    try {
      await ensureAuthenticated();
      final uid = currentUserId ?? 'guest_${DateTime.now().millisecondsSinceEpoch}';

      await _firestore
          .collection(FirestorePaths.matches)
          .doc(matchCode)
          .set({
        'matchCode': matchCode,
        'title': '$team1Name vs $team2Name',
        'team1Name': team1Name,
        'team2Name': team2Name,
        'maxOvers': maxOvers,
        'currentInning': 1,
        'status': 'ongoing',
        'target': 0,
        'result': '',
        'winner': '',
        'createdBy': uid,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'team1': {
          'name': team1Name,
          'flag': '', // Set by UI layer
          'players': team1Players,
          'score': 0,
          'wickets': 0,
          'overs': 0,
          'balls': 0,
          'extras': {'wides': 0, 'noBalls': 0},
          'recentBalls': <String>[],
        },
        'team2': {
          'name': team2Name,
          'flag': '', // Set by UI layer
          'players': team2Players,
          'score': 0,
          'wickets': 0,
          'overs': 0,
          'balls': 0,
          'extras': {'wides': 0, 'noBalls': 0},
          'recentBalls': <String>[],
        },
        'ballByBall': <String>['Match started: $team1Name batting first.'],
      });
      return FirestoreResult.success(null);
    } on FirebaseException catch (e) {
      return FirestoreResult.failure(e.message ?? 'Firestore error (${e.code})');
    } catch (e) {
      return FirestoreResult.failure('Failed to create match: $e');
    }
  }

  /// Update match score
  Future<FirestoreResult<void>> updateMatchScore({
    required String matchCode,
    required int currentInning,
    required int score,
    required int wickets,
    required int overs,
    required int balls,
    required List<String> recentBalls,
    required int widesCount,
    required int noBallsCount,
    String? matchStatus,
    String? resultText,
    int? target,
  }) async {
    try {
      await ensureAuthenticated();

      final inningField = currentInning == 1 ? 'team1' : 'team2';

      final updateData = <String, dynamic>{
        '$inningField.score': score,
        '$inningField.wickets': wickets,
        '$inningField.overs': overs,
        '$inningField.balls': balls,
        '$inningField.recentBalls': recentBalls,
        '$inningField.extras': {
          'wides': widesCount,
          'noBalls': noBallsCount,
        },
        'currentInning': currentInning,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (matchStatus != null) {
        updateData['status'] = matchStatus;
      }
      if (resultText != null) {
        updateData['result'] = resultText;
      }
      if (target != null) {
        updateData['target'] = target;
      }

      await _firestore
          .collection(FirestorePaths.matches)
          .doc(matchCode)
          .update(updateData);

      return FirestoreResult.success(null);
    } on FirebaseException catch (e) {
      return FirestoreResult.failure(e.message ?? 'Firestore error (${e.code})');
    } catch (e) {
      return FirestoreResult.failure('Failed to update score: $e');
    }
  }

  /// Stream a single match document
  Stream<DocumentSnapshot<Map<String, dynamic>>> watchMatch(String matchCode) {
    try {
      return _firestore
          .collection(FirestorePaths.matches)
          .doc(matchCode)
          .snapshots();
    } catch (e) {
      debugPrint('watchMatch fallback: $e');
      return const Stream.empty();
    }
  }

  /// Stream all active matches (limited)
  Stream<QuerySnapshot<Map<String, dynamic>>> watchActiveMatches({int limit = 15}) {
    try {
      return _firestore
          .collection(FirestorePaths.matches)
          .where('status', isEqualTo: 'ongoing')
          .limit(limit)
          .snapshots();
    } catch (e) {
      debugPrint('watchActiveMatches fallback: $e');
      return const Stream.empty();
    }
  }

  /// Get a match document by code
  Future<FirestoreResult<DocumentSnapshot<Map<String, dynamic>>>> getMatch(
    String matchCode,
  ) async {
    try {
      final doc = await _firestore
          .collection(FirestorePaths.matches)
          .doc(matchCode)
          .get();
      return FirestoreResult.success(doc);
    } on FirebaseException catch (e) {
      return FirestoreResult.failure(e.message ?? 'Failed to get match');
    } catch (e) {
      return FirestoreResult.failure('Failed to get match: $e');
    }
  }

  /// Complete a match
  Future<FirestoreResult<void>> completeMatch({
    required String matchCode,
    required String result,
    required String winner,
  }) async {
    try {
      await ensureAuthenticated();

      await _firestore
          .collection(FirestorePaths.matches)
          .doc(matchCode)
          .update({
        'status': 'completed',
        'result': result,
        'winner': winner,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return FirestoreResult.success(null);
    } on FirebaseException catch (e) {
      return FirestoreResult.failure(e.message ?? 'Failed to complete match');
    } catch (e) {
      return FirestoreResult.failure('Failed to complete match: $e');
    }
  }
}
