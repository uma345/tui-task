import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tui_hub_mobility/core/network/dio_client.dart';
import 'package:tui_hub_mobility/core/network/retry_interceptor.dart';

import '../../fixtures/http_fixture.dart';

class _ForwardedError extends ErrorInterceptorHandler {
  DioException? error;

  @override
  void next(DioException error) {
    this.error = error;
  }
}

void main() {
  late Dio dio;
  setUp(() => dio = createDio(Uri.parse('http://fixture.test')));
  tearDown(() => dio.close(force: true));

  test(
    'retries GET timeouts twice and can recover on the third attempt',
    () async {
      var attempts = 0;
      dio.httpClientAdapter = StubHttpAdapter((request) {
        if (++attempts < 3) {
          throw DioException(
            requestOptions: request,
            type: DioExceptionType.receiveTimeout,
          );
        }
        return jsonResponse({'connections': []});
      });
      expect((await dio.get<Map<String, dynamic>>('/connections')).data, {
        'connections': [],
      });
      expect(attempts, 3);
    },
  );

  test('stops after three timeout attempts', () async {
    var attempts = 0;
    dio.httpClientAdapter = StubHttpAdapter((request) {
      attempts++;
      throw DioException(
        requestOptions: request,
        type: DioExceptionType.connectionTimeout,
      );
    });
    await expectLater(
      dio.get<Map<String, dynamic>>('/connections'),
      throwsA(
        isA<DioException>().having(
          (error) => error.type,
          'type',
          DioExceptionType.connectionTimeout,
        ),
      ),
    );
    expect(attempts, 3);
  });

  test('cancellation during timeout backoff prevents a retry', () async {
    final token = CancelToken();
    final request = RequestOptions(
      path: '/connections',
      method: 'GET',
      cancelToken: token,
    );
    final timeout = DioException(
      requestOptions: request,
      type: DioExceptionType.receiveTimeout,
    );
    final handler = _ForwardedError();
    var retries = 0;
    dio.httpClientAdapter = StubHttpAdapter((_) {
      retries++;
      return jsonResponse({'connections': []});
    });

    final backoff = RetryInterceptor(dio).onError(timeout, handler);
    expect(handler.error, isNull);
    expect(token.isCancelled, isFalse);
    token.cancel();
    await backoff;

    expect(handler.error, same(token.cancelError));
    expect(retries, 0);
  });

  test('leaves a timed-out POST to the caller', () async {
    var requests = 0;
    dio.httpClientAdapter = StubHttpAdapter((request) {
      requests++;
      throw DioException(
        requestOptions: request,
        type: DioExceptionType.receiveTimeout,
      );
    });
    await expectLater(
      dio.post<Object?>('/connections'),
      throwsA(isA<DioException>()),
    );
    expect(requests, 1);
  });
}
