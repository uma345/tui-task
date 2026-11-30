import 'package:dio/dio.dart';

class RetryInterceptor extends Interceptor {
  RetryInterceptor(this._dio);
  final Dio _dio;

  static const _attempt = 'timeoutRetries';

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    final attempt = request.extra[_attempt] as int? ?? 0;
    final timeout =
        err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout;
    if (!timeout ||
        request.method != 'GET' ||
        attempt >= 2 ||
        (request.cancelToken?.isCancelled ?? false)) {
      handler.next(request.cancelToken?.cancelError ?? err);
      return;
    }

    final pause = Future<void>.delayed(
      Duration(milliseconds: 250 * (attempt + 1)),
    );
    final token = request.cancelToken;
    await (token == null ? pause : Future.any<void>([pause, token.whenCancel]));
    final cancellation = token?.cancelError;
    if (cancellation != null) {
      handler.next(cancellation);
      return;
    }

    try {
      final response = await _dio.fetch<Object?>(
        request.copyWith(extra: {...request.extra, _attempt: attempt + 1}),
      );
      handler.resolve(response);
    } on DioException catch (error) {
      handler.next(error);
    }
  }
}
