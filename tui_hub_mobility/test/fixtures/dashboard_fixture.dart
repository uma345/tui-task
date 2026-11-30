import 'dart:async';

import 'package:tui_hub_mobility/features/dashboard/domain/entities/destination.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/flight_leg.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/geo_coordinate.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/services/shortest_path_solver.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/usecases/calculate_journey.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/usecases/fetch_connections.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/usecases/fetch_destinations.dart';
import 'package:tui_hub_mobility/features/dashboard/presentation/cubit/dashboard_cubit.dart';

const _alder = GeoCoordinate(24, 175);
const _brook = GeoCoordinate(26, -177);
const _cedar = GeoCoordinate(28, -172);

const fixtureLegs = [
  FlightLeg(
    from: 'Alder',
    to: 'Cedar',
    price: 1800,
    origin: _alder,
    destination: _cedar,
  ),
  FlightLeg(
    from: 'Alder',
    to: 'Brook',
    price: 700,
    origin: _alder,
    destination: _brook,
  ),
  FlightLeg(
    from: 'Brook',
    to: 'Cedar',
    price: 500,
    origin: _brook,
    destination: _cedar,
  ),
];

const fixtureCities = [
  Destination('Alder'),
  Destination('Brook'),
  Destination('Cedar'),
];

class FixtureRepository implements DashboardRepository {
  @override
  Future<List<FlightLeg>> fetchConnections() async => fixtureLegs;

  @override
  Future<List<Destination>> fetchDestinations() async => fixtureCities;
}

DashboardCubit fixtureDashboard({
  DashboardRepository? repository,
  JourneySearch? search,
}) {
  final source = repository ?? FixtureRepository();
  const calculate = CalculateJourney(ShortestPathSolver());
  return DashboardCubit(
    FetchConnections(source),
    FetchDestinations(source),
    search ?? (query) async => calculate(query),
  );
}

class RefreshingFixtureRepository extends FixtureRepository {
  int loads = 0;
  final refreshed = Completer<List<FlightLeg>>();

  @override
  Future<List<FlightLeg>> fetchConnections() async {
    return ++loads == 1 ? fixtureLegs : refreshed.future;
  }
}
