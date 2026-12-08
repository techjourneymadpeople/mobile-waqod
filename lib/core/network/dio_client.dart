import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqod/core/errors/app_exception.dart';
import 'package:waqod/core/network/api_constants.dart';
import 'package:waqod/core/network/api_result.dart';

/// Riverpod provider for the centralized [DioClient].
final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient();
});

/// Centralized HTTP client configured for MyQuran API v3.
class DioClient {
  DioClient({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: ApiConstants.baseUrl,
                connectTimeout: ApiConstants.connectTimeout,
                receiveTimeout: ApiConstants.receiveTimeout,
                sendTimeout: ApiConstants.sendTimeout,
                headers: const <String, String>{
                  'Accept': 'application/json',
                  'Content-Type': 'application/json',
                },
              ),
            );

  final Dio _dio;

  /// Exposes the underlying [Dio] instance for data source requests.
  Dio get dio => _dio;

  /// Executes [request] and maps Dio or parsing failures into [ApiFailure].
  Future<ApiResult<T>> execute<T>(Future<T> Function() request) async {
    try {
      final result = await request();
      return ApiSuccess<T>(result);
    } on DioException catch (error) {
      return ApiFailure<T>(mapDioException(error));
    } on FormatException catch (error) {
      return ApiFailure<T>(
        NetworkException(
          message: 'Malformed response: ${error.message}',
          type: NetworkErrorType.malformedResponse,
        ),
      );
    } on TypeError catch (error) {
      return ApiFailure<T>(
        NetworkException(
          message: 'Unexpected response format: $error',
          type: NetworkErrorType.malformedResponse,
        ),
      );
    } catch (error) {
      return ApiFailure<T>(
        NetworkException(
          message: 'Unexpected error: $error',
          type: NetworkErrorType.unknown,
        ),
      );
    }
  }

  /// Maps a [DioException] to a domain-friendly [NetworkException].
  static NetworkException mapDioException(DioException error) {
    final statusCode = error.response?.statusCode;

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return NetworkException(
          message: 'Request timed out. Please try again.',
          type: NetworkErrorType.timeout,
          statusCode: statusCode,
        );
      case DioExceptionType.connectionError:
        return NetworkException(
          message: 'No internet connection or host unreachable.',
          type: NetworkErrorType.connection,
          statusCode: statusCode,
        );
      case DioExceptionType.cancel:
        return NetworkException(
          message: 'Request was cancelled.',
          type: NetworkErrorType.cancelled,
          statusCode: statusCode,
        );
      case DioExceptionType.badResponse:
        return _mapStatusCode(statusCode);
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return NetworkException(
          message: error.message ?? 'Unknown network error occurred.',
          type: NetworkErrorType.unknown,
          statusCode: statusCode,
        );
    }
  }

  static NetworkException _mapStatusCode(int? statusCode) {
    switch (statusCode) {
      case 400:
        return const NetworkException(
          message: 'Invalid request parameters.',
          type: NetworkErrorType.badRequest,
          statusCode: 400,
        );
      case 404:
        return const NetworkException(
          message: 'Requested resource was not found.',
          type: NetworkErrorType.notFound,
          statusCode: 404,
        );
      case 429:
        return const NetworkException(
          message: 'Too many requests. Please wait before retrying.',
          type: NetworkErrorType.rateLimited,
          statusCode: 429,
        );
      case 500:
      case 503:
        return NetworkException(
          message: 'Server is currently unavailable. Please try again later.',
          type: NetworkErrorType.serverError,
          statusCode: statusCode,
        );
      default:
        return NetworkException(
          message: 'Server returned an unexpected status ($statusCode).',
          type: NetworkErrorType.unknown,
          statusCode: statusCode,
        );
    }
  }
}
