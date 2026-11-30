import 'package:dio/dio.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:tui_hub_mobility/core/errors/error_mapper.dart';
import 'package:tui_hub_mobility/core/errors/failure.dart';
import 'package:tui_hub_mobility/features/dashboard/data/datasources/dashboard_remote_data_source.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/destination.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/flight_leg.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/repositories/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  const DashboardRepositoryImpl(this._remote, this._baseUrl);

  final DashboardRemoteDataSource _remote;
  final Uri _baseUrl;

  @override
  Future<List<FlightLeg>> fetchConnections() {
    return _request(() async {
      final connections = await _remote.fetchConnections();
      return connections.map((connection) => connection.toDomain()).toList();
    });
  }

  @override
  Future<List<Destination>> fetchDestinations() {
    return _request(() async {
      final destinations = await _remote.fetchDestinations();
      return destinations
          .map((destination) => destination.toDomain(_baseUrl))
          .toList();
    });
  }

  Future<T> _request<T>(Future<T> Function() fetch) async {
    try {
      return await fetch();
    } on DioException catch (error) {
      if (error.type == DioExceptionType.unknown && error.error is Error) {
        rethrow;
      }
      throw mapDioError(error);
    } on CheckedFromJsonException {
      throw const Failure(FailureKind.malformed);
    } on FormatException {
      throw const Failure(FailureKind.malformed);
    }
  }
}
