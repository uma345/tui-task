import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:tui_hub_mobility/core/config/api_config.dart';
import 'package:tui_hub_mobility/core/network/dio_client.dart';
import 'package:tui_hub_mobility/features/dashboard/data/api/dashboard_api.dart';
import 'package:tui_hub_mobility/features/dashboard/data/datasources/dashboard_remote_data_source.dart';
import 'package:tui_hub_mobility/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/services/shortest_path_solver.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/usecases/calculate_journey.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/usecases/fetch_connections.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/usecases/fetch_destinations.dart';
import 'package:tui_hub_mobility/features/dashboard/presentation/cubit/dashboard_cubit.dart';

void registerDependencies(GetIt services) {
  final baseUrl = apiBaseUrl;
  services
    ..registerLazySingleton(
      () => createDio(baseUrl),
      dispose: (dio) => dio.close(force: true),
    )
    ..registerLazySingleton(() => DashboardApi(services<Dio>()))
    ..registerLazySingleton(() => DashboardRemoteDataSource(services()))
    ..registerLazySingleton<DashboardRepository>(
      () => DashboardRepositoryImpl(services(), baseUrl),
    )
    ..registerLazySingleton(ShortestPathSolver.new)
    ..registerLazySingleton(() => FetchConnections(services()))
    ..registerLazySingleton(() => FetchDestinations(services()))
    ..registerLazySingleton(() => CalculateJourney(services()))
    ..registerFactory(
      () => DashboardCubit(
        services(),
        services(),
        (query) => compute(services<CalculateJourney>().call, query),
      ),
    );
}
