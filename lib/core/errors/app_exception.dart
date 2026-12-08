/// Base exception type for domain and infrastructure errors in Waqod.
sealed class AppException implements Exception {
  const AppException({
    required this.message,
    this.statusCode,
  });

  final String message;
  final int? statusCode;

  @override
  String toString() => '$runtimeType(statusCode: $statusCode, message: $message)';
}

/// Categorized network failure types aligned with MyQuran API error handling.
enum NetworkErrorType {
  timeout,
  connection,
  badRequest,
  notFound,
  rateLimited,
  serverError,
  cancelled,
  malformedResponse,
  unknown,
}

/// Represents a failure originating from HTTP/network operations.
final class NetworkException extends AppException {
  const NetworkException({
    required super.message,
    required this.type,
    super.statusCode,
  });

  final NetworkErrorType type;

  /// Whether the failure is transient and eligible for a limited retry.
  bool get isTransient =>
      type == NetworkErrorType.timeout ||
      type == NetworkErrorType.connection ||
      type == NetworkErrorType.serverError;
}
