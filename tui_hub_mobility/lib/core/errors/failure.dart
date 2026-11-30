import 'package:equatable/equatable.dart';

enum FailureKind {
  network,
  timeout,
  unauthorized,
  server,
  request,
  malformed,
  cancelled,
}

class Failure extends Equatable implements Exception {
  const Failure(this.kind, {this.statusCode});

  final FailureKind kind;
  final int? statusCode;

  bool get canRetry => switch (kind) {
    FailureKind.network || FailureKind.timeout || FailureKind.server => true,
    _ => false,
  };

  @override
  List<Object?> get props => [kind, statusCode];
}
