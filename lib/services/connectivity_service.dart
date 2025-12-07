import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();

  // Check if device is connected to internet
  Future<bool> isConnected() async {
    try {
      final result = await _connectivity.checkConnectivity();
      return result != ConnectivityResult.none;
    } catch (e) {
      return false;
    }
  }

  // Stream of connectivity changes
  Stream<ConnectivityResult>
  get connectivityStream => _connectivity.onConnectivityChanged.map((
    dynamic results,
  ) {
    // Newer versions of connectivity_plus may return a List<ConnectivityResult>
    // while older versions return a single ConnectivityResult. Normalize both.
    if (results is List<ConnectivityResult>) {
      return results.isNotEmpty ? results.first : ConnectivityResult.none;
    }
    if (results is ConnectivityResult) return results;
    return ConnectivityResult.none;
  });

  // Check if connected to WiFi or mobile data
  Future<bool> hasInternetConnection() async {
    final connectivityResult = await _connectivity.checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }
}
