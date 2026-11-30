import 'package:flutter_test/flutter_test.dart';
import 'package:tui_hub_mobility/core/errors/failure.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/journey.dart';
import 'package:tui_hub_mobility/features/dashboard/presentation/cubit/dashboard_state.dart';

import '../../../../fixtures/dashboard_fixture.dart';

void main() {
  final ready = const DashboardState.initial().copyWith(
    status: DashboardStatus.ready,
    destinations: fixtureCities,
    departure: 'Alder',
    destination: 'Cedar',
  );

  group('search eligibility', () {
    test('valid distinct cities are searchable when ready', () {
      expect(ready.canSearch, isTrue);
    });

    test('blocks incomplete, identical and obsolete selections', () {
      for (final state in [
        ready.copyWith(clearDeparture: true),
        ready.copyWith(clearDestination: true),
        ready.copyWith(destination: 'Alder'),
        ready.copyWith(destination: 'Unknown'),
      ]) {
        expect(state.canSearch, isFalse, reason: state.toString());
      }
    });

    test('blocks loading, refresh and duplicate search', () {
      for (final state in [
        ready.copyWith(status: DashboardStatus.loading),
        ready.copyWith(refreshing: true),
        ready.copyWith(journeyStatus: JourneyStatus.searching),
      ]) {
        expect(state.canSearch, isFalse, reason: state.toString());
      }
    });
  });

  group('copyWith', () {
    final journey = Journey(fixtureLegs.skip(1), 1200);
    const failure = Failure(FailureKind.network);
    final populated = ready.copyWith(journey: journey, failure: failure);

    test('preserves omitted values and replaces supplied values', () {
      expect(populated.copyWith(), populated);
      final replacement = populated.copyWith(
        departure: 'Brook',
        destination: 'Alder',
        journey: Journey([fixtureLegs[2]], 500),
        failure: const Failure(FailureKind.timeout),
      );
      expect(replacement.departure, 'Brook');
      expect(replacement.destination, 'Alder');
      expect(replacement.journey?.totalPrice, 500);
      expect(replacement.failure, const Failure(FailureKind.timeout));
      expect(replacement.destinations, fixtureCities);
      expect(replacement, isNot(populated));
    });

    test('clearing flags take precedence over supplied values', () {
      final cleared = populated.copyWith(
        departure: 'Brook',
        clearDeparture: true,
        destination: 'Alder',
        clearDestination: true,
        journey: journey,
        clearJourney: true,
        failure: failure,
        clearFailure: true,
      );
      expect(
        (
          cleared.departure,
          cleared.destination,
          cleared.journey,
          cleared.failure,
        ),
        (null, null, null, null),
      );
      expect(cleared.destinations, fixtureCities);
      expect(cleared.status, DashboardStatus.ready);
    });

    test('takes an immutable snapshot of the destination list', () {
      final destinations = fixtureCities.toList();
      final snapshot = ready.copyWith(destinations: destinations);
      destinations.clear();
      expect(snapshot, ready);
      expect(snapshot.destinations.clear, throwsUnsupportedError);
    });
  });
}
