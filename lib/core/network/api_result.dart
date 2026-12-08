import 'package:waqod/core/errors/app_exception.dart';

/// Typed result wrapper for network and repository operations.
sealed class ApiResult<T> {
  const ApiResult();
}

/// Represents a successful response containing [data].
final class ApiSuccess<T> extends ApiResult<T> {
  const ApiSuccess(this.data);

  final T data;
}

/// Represents a failed operation containing [exception].
final class ApiFailure<T> extends ApiResult<T> {
  const ApiFailure(this.exception);

  final AppException exception;
}
