import 'package:tui_hub_mobility/features/dashboard/data/api/dashboard_api.dart';
import 'package:tui_hub_mobility/features/dashboard/data/models/connection_model.dart';
import 'package:tui_hub_mobility/features/dashboard/data/models/destination_model.dart';

class DashboardRemoteDataSource {
  const DashboardRemoteDataSource(this._api);
  final DashboardApi _api;

  Future<List<ConnectionModel>> fetchConnections() async {
    final response = await _api.connections();
    return response.connections;
  }

  Future<List<DestinationModel>> fetchDestinations() async {
    final response = await _api.cities();
    return response.cities;
  }
}
