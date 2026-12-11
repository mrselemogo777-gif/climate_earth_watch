import 'package:flutter/foundation.dart';

class ApiConfig {
  /// Base URL for the Pula Watch backend.
  ///
  /// Override at build time with:
  ///   flutter run --dart-define=API_BASE_URL=https://api.pulawatch.org
  ///
  /// Falls back to the Android emulator address (10.0.2.2) in debug mode.
  static String get baseUrl {
    const fromEnv = String.fromEnvironment('API_BASE_URL');
    if (fromEnv.isNotEmpty) return fromEnv;
    if (kReleaseMode) {
      // Production default — update when deployed
      return 'https://pula-watch.onrender.com';
    }
    // Debug default — Android emulator → host
    return 'https://pula-watch.onrender.com';
  }
}
