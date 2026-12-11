/// Resolves the Symfony API base URL.
///
/// Defaults to the live backend so the app works out of the box on any
/// device. Override with `--dart-define=API_BASE_URL=http://127.0.0.1:8000`
/// (pair with `adb reverse tcp:8000 tcp:8000` on a physical device).
class ApiConfig {
  static const String _liveUrl = 'https://hostelmanage.in';
  static const String _override = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl => _override.isNotEmpty ? _override : _liveUrl;

  static String get apiBaseUrl => '$baseUrl/api';
}
