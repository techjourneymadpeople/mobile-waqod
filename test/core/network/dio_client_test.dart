import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waqod/core/errors/app_exception.dart';
import 'package:waqod/core/network/api_constants.dart';
import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/core/network/dio_client.dart';

void main() {
  group('ApiConstants', () {
    test('uses MyQuran v3 base URL by default', () {
      expect(ApiConstants.baseUrl, 'https://api.myquran.com/v3');
      expect(ApiConstants.apiDocsUrl, 'https://api.myquran.com/v3/doc');
    });
  });

  group('DioClient', () {
    test('provides configured Dio instance via Riverpod', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final client = container.read(dioClientProvider);
      expect(client.dio.options.baseUrl, ApiConstants.baseUrl);
      expect(client.dio.options.connectTimeout, ApiConstants.connectTimeout);
    });

    test('execute returns ApiSuccess when request succeeds', () async {
      final client = DioClient();
      final result = await client.execute(() async => 'ok');

      expect(result, isA<ApiSuccess<String>>());
      expect((result as ApiSuccess<String>).data, 'ok');
    });

    test('execute maps timeout DioException to transient NetworkException',
        () async {
      final client = DioClient();
      final requestOptions = RequestOptions(path: '/test');

      final result = await client.execute<String>(() async {
        throw DioException(
          requestOptions: requestOptions,
          type: DioExceptionType.connectionTimeout,
        );
      });

      expect(result, isA<ApiFailure<String>>());
      final exception = (result as ApiFailure<String>).exception;
      expect(exception, isA<NetworkException>());
      final netException = exception as NetworkException;
      expect(netException.type, NetworkErrorType.timeout);
      expect(netException.isTransient, isTrue);
    });

    test('mapDioException maps 400, 404, 429, 500, and 503 status codes', () {
      final requestOptions = RequestOptions(path: '/test');
      final cases = <(int, NetworkErrorType, bool)>[
        (400, NetworkErrorType.badRequest, false),
        (404, NetworkErrorType.notFound, false),
        (429, NetworkErrorType.rateLimited, false),
        (500, NetworkErrorType.serverError, true),
        (503, NetworkErrorType.serverError, true),
      ];

      for (final (statusCode, expectedType, expectedTransient) in cases) {
        final exception = DioClient.mapDioException(
          DioException(
            requestOptions: requestOptions,
            type: DioExceptionType.badResponse,
            response: Response<void>(
              requestOptions: requestOptions,
              statusCode: statusCode,
            ),
          ),
        );

        expect(exception.statusCode, statusCode);
        expect(exception.type, expectedType);
        expect(exception.isTransient, expectedTransient);
      }
    });

    test('execute maps FormatException to malformedResponse', () async {
      final client = DioClient();
      final result = await client.execute<String>(() async {
        throw const FormatException('Invalid JSON');
      });

      expect(result, isA<ApiFailure<String>>());
      final exception =
          (result as ApiFailure<String>).exception as NetworkException;
      expect(exception.type, NetworkErrorType.malformedResponse);
      expect(exception.isTransient, isFalse);
    });
  });
}
