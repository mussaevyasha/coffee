/// App-wide configuration.
abstract final class ApiConfig {
  /// Base URL of the brewclub backend.
  ///
  /// Override with `--dart-define=API_BASE_URL=http://10.0.2.2:8081/api/v1`
  /// on the Android emulator.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8081/api/v1',
  );
}
