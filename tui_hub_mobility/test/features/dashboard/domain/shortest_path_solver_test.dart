import 'package:flutter_test/flutter_test.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/flight_leg.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/geo_coordinate.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/journey.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/services/shortest_path_solver.dart';

const start = GeoCoordinate(12, 175);
const end = GeoCoordinate(14, -175);

FlightLeg leg(String from, String to, int price) => FlightLeg(
  from: from,
  to: to,
  price: price,
  origin: start,
  destination: end,
);

void main() {
  const solver = ShortestPathSolver();
  final direct = leg('Aster', 'Cedar', 50);
  final first = leg('Aster', 'Birch', 0);
  final second = leg('Birch', 'Cedar', 12);
  final third = leg('Cedar', 'Dune', 4);
  final cycle = leg('Birch', 'Aster', 0);

  test('returns a direct flight and its price', () {
    final journey = solver.solve([direct], 'Aster', 'Cedar');
    expect(journey, Journey([direct], 50));
    expect(journey?.stops, 0);
  });

  test('takes the cheaper multi-leg journey through a zero-price cycle', () {
    final journey = solver.solve(
      [direct, third, cycle, second, first],
      'Aster',
      'Dune',
    );
    expect(journey, Journey([first, second, third], 16));
    expect(journey?.stops, 2);
  });

  test(
    'uses a cheaper parallel flight and keeps the first equal-priced one',
    () {
      final cheaper = leg('Aster', 'Cedar', 12);
      const equal = FlightLeg(
        from: 'Aster',
        to: 'Cedar',
        price: 12,
        origin: end,
        destination: start,
      );
      expect(
        solver.solve([direct, cheaper, equal], 'Aster', 'Cedar'),
        Journey([cheaper], 12),
      );
      expect(
        solver.solve([direct, equal, cheaper], 'Aster', 'Cedar'),
        Journey([equal], 12),
      );
    },
  );

  test('has a deterministic tie-break independent of city insertion order', () {
    final other = leg('Aster', 'Alder', 0);
    final otherEnd = leg('Alder', 'Cedar', 12);
    final graph = [first, second, other, otherEnd];
    final expected = Journey([other, otherEnd], 12);
    expect(solver.solve(graph, 'Aster', 'Cedar'), expected);
    expect(solver.solve(graph.reversed, 'Aster', 'Cedar'), expected);
  });

  test('handles directed, disconnected, empty and invalid selections', () {
    final graph = [direct, leg('Dune', 'Elm', 5)];
    expect(solver.solve(graph, 'Cedar', 'Aster'), isNull);
    expect(solver.solve(graph, 'Aster', 'Elm'), isNull);
    expect(solver.solve(graph, 'Aster', 'Aster'), isNull);
    expect(solver.solve(graph, 'Unknown', 'Cedar'), isNull);
    expect(solver.solve(graph, 'Aster', 'Unknown'), isNull);
    expect(solver.solve([], 'Aster', 'Cedar'), isNull);
  });

  test('journey owns an immutable list and equality includes coordinates', () {
    final legs = [direct];
    final journey = Journey(legs, 50);
    legs.clear();
    expect(journey.legs, [direct]);
    expect(journey.legs.clear, throwsUnsupportedError);
    expect(leg('Aster', 'Cedar', 50), direct);
    expect(const GeoCoordinate(12, 175), start);
    expect(const GeoCoordinate(12, 174), isNot(start));
  });
}
