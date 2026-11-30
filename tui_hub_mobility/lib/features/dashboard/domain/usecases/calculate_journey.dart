import 'package:tui_hub_mobility/features/dashboard/domain/entities/flight_leg.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/journey.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/services/shortest_path_solver.dart';

typedef JourneyQuery = ({List<FlightLeg> connections, String from, String to});

class CalculateJourney {
  const CalculateJourney(this._solver);
  final ShortestPathSolver _solver;

  Journey? call(JourneyQuery query) =>
      _solver.solve(query.connections, query.from, query.to);
}
