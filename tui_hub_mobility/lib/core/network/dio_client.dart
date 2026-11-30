import 'package:dio/dio.dart';
import 'package:tui_hub_mobility/core/network/retry_interceptor.dart';

Dio createDio(Uri baseUrl) {
  const timeout = Duration(seconds: 12);
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl.toString(),
      connectTimeout: timeout,
      receiveTimeout: timeout,
      receiveDataWhenStatusError: false,
    ),
  );
  dio.interceptors.add(RetryInterceptor(dio));
  // Retrofit fetches both endpoints as Map<String, dynamic>. Dio runs
  // response interceptors before applying that generic cast.
  dio.interceptors.add(
    InterceptorsWrapper(
      onResponse: (response, handler) {
        if (response.data is Map<String, dynamic>) {
          handler.next(response);
          return;
        }
        handler.reject(
          DioException(
            requestOptions: response.requestOptions,
            response: response,
            error: const FormatException('Expected a JSON object'),
          ),
        );
      },
    ),
  );
  return dio;
}
