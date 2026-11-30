import 'package:tui_hub_mobility/features/dashboard/domain/entities/destination.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/flight_leg.dart';

abstract interface class DashboardRepository {
  Future<List<FlightLeg>> fetchConnections();
  Future<List<Destination>> fetchDestinations();
}
