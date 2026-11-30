import 'package:dio/dio.dart';
import 'package:tui_hub_mobility/core/errors/failure.dart';

Failure mapDioError(DioException error) {
  final status = error.response?.statusCode;
  final kind = switch (error.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => FailureKind.timeout,
    DioExceptionType.cancel => FailureKind.cancelled,
    DioExceptionType.badResponse when status == 401 || status == 403 =>
      FailureKind.unauthorized,
    DioExceptionType.badResponse when status != null && status >= 500 =>
      FailureKind.server,
    DioExceptionType.badResponse ||
    DioExceptionType.badCertificate => FailureKind.request,
    DioExceptionType.unknown when error.error is FormatException =>
      FailureKind.malformed,
    _ => FailureKind.network,
  };
  return Failure(kind, statusCode: status);
}
