import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:tui_hub_mobility/features/dashboard/data/models/connections_response.dart';
import 'package:tui_hub_mobility/features/dashboard/data/models/destinations_response.dart';

part 'dashboard_api.g.dart';

@RestApi()
abstract class DashboardApi {
  factory DashboardApi(Dio dio) = _DashboardApi;

  @GET('/connections')
  Future<ConnectionsResponse> connections();

  @GET('/cities')
  Future<DestinationsResponse> cities();
}
