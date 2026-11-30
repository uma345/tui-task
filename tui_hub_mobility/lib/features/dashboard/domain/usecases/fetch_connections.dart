import 'package:tui_hub_mobility/features/dashboard/domain/entities/flight_leg.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/repositories/dashboard_repository.dart';

class FetchConnections {
  const FetchConnections(this._repository);
  final DashboardRepository _repository;

  Future<List<FlightLeg>> call() => _repository.fetchConnections();
}
