import 'package:tui_hub_mobility/features/dashboard/domain/entities/flight_leg.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/journey.dart';

class ShortestPathSolver {
  const ShortestPathSolver();

  Journey? solve(Iterable<FlightLeg> connections, String from, String to) {
    if (from == to) return null;

    final outgoing = <String, List<FlightLeg>>{};
    final cities = <String>{};
    for (final leg in connections) {
      cities.addAll([leg.from, leg.to]);
      (outgoing[leg.from] ??= []).add(leg);
    }
    if (!cities.contains(from) || !cities.contains(to)) return null;

    final bestPrices = {from: 0};
    final predecessors = <String, FlightLeg>{};
    final visited = <String>{};

    while (true) {
      MapEntry<String, int>? cheapest;
      for (final entry in bestPrices.entries) {
        if (visited.contains(entry.key)) continue;
        if (cheapest == null ||
            entry.value < cheapest.value ||
            (entry.value == cheapest.value &&
                entry.key.compareTo(cheapest.key) < 0)) {
          cheapest = entry;
        }
      }
      if (cheapest == null) return null;

      final city = cheapest.key;
      final price = cheapest.value;
      visited.add(city);
      if (city == to) {
        final reversed = <FlightLeg>[];
        var leg = predecessors[to];
        while (leg != null) {
          reversed.add(leg);
          leg = predecessors[leg.from];
        }
        return Journey(reversed.reversed, price);
      }

      for (final flight in outgoing[city] ?? const <FlightLeg>[]) {
        if (visited.contains(flight.to)) continue;
        final candidate = price + flight.price;
        final known = bestPrices[flight.to];
        // Keep the first predecessor when two routes have the same price.
        if (known == null || candidate < known) {
          bestPrices[flight.to] = candidate;
          predecessors[flight.to] = flight;
        }
      }
    }
  }
}
