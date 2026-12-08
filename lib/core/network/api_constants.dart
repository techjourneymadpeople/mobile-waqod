/// Centralized environment and API configuration for MyQuran API v3.
///
/// Endpoints are intentionally omitted until verified against the official
/// documentation at [apiDocsUrl].
abstract final class ApiConstants {
  /// Base URL for MyQuran API v3, overridable via `--dart-define=MYQURAN_BASE_URL=...`.
  static const String baseUrl = String.fromEnvironment(
    'MYQURAN_BASE_URL',
    defaultValue: 'https://api.myquran.com/v3',
  );

  /// Official API documentation reference.
  static const String apiDocsUrl = 'https://api.myquran.com/v3/doc';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 15);
}
