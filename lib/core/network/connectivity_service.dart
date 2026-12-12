/// CricScore Production — Connectivity Service
/// Checks internet connectivity status.

import 'dart:async';
import 'package:http/http.dart' as http;

/// Connectivity status
enum ConnectivityStatus {
  online,
  offline,
  unknown,
}

/// Service to monitor and check internet connectivity
class ConnectivityService {
  static const String _testUrl = 'https://www.google.com';
  static const Duration _timeout = Duration(seconds: 5);

  final http.Client _client;

  ConnectivityService({http.Client? client})
      : _client = client ?? http.Client();

  /// Check if device has internet access
  Future<ConnectivityStatus> checkConnection() async {
    try {
      final response = await _client
          .get(Uri.parse(_testUrl))
          .timeout(_timeout);
      if (response.statusCode >= 200 && response.statusCode < 400) {
        return ConnectivityStatus.online;
      }
      return ConnectivityStatus.offline;
    } catch (_) {
      return ConnectivityStatus.offline;
    }
  }

  /// Stream of connectivity changes (polling-based fallback)
  Stream<ConnectivityStatus> watchConnection({Duration interval = const Duration(seconds: 10)}) async* {
    ConnectivityStatus? lastStatus;
    while (true) {
      final status = await checkConnection();
      if (lastStatus != status) {
        yield status;
        lastStatus = status;
      }
      await Future.delayed(interval);
    }
  }

  void dispose() {
    _client.close();
  }
}
