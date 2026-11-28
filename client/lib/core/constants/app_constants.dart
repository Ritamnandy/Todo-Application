import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Application-wide constants.
class AppConstants {
  AppConstants._();

  /// Display name of the application.
  static const String appName = 'Taskify';

  /// Current application version (pubspec version).
  static const String version = '1.0.0';

  /// Backend URL loaded from the client .env file.
  static String get defaultBaseUrl {
    return dotenv.env['API_BASE_URL']?.trim().isNotEmpty == true
        ? dotenv.env['API_BASE_URL']!.trim()
        : 'http://10.0.2.2:3000';
  }
}
