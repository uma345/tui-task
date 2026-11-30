import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tui_hub_mobility/app/injection_container.dart';
import 'package:tui_hub_mobility/core/errors/failure.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/destination.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/flight_leg.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/journey.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:tui_hub_mobility/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:tui_hub_mobility/features/dashboard/presentation/cubit/dashboard_state.dart';

import '../../../../fixtures/dashboard_fixture.dart';

class _Repository extends Mock implements DashboardRepository {}

void main() {
  late _Repository repo;

  setUp(() {
    repo = _Repository();
    when(repo.fetchConnections).thenAnswer((_) async => fixtureLegs);
    when(repo.fetchDestinations).thenAnswer((_) async => fixtureCities);
  });

  group('loading', () {
    blocTest<DashboardCubit, DashboardState>(
      'emits loading followed by ready with both endpoints selectable',
      build: () => fixtureDashboard(repository: repo),
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<DashboardState>().having(
          (s) => s.status,
          'status',
          DashboardStatus.loading,
        ),
        isA<DashboardState>().having(
          (s) => s.destinations,
          'cities',
          fixtureCities,
        ),
      ],
    );

    test('optional metadata failure leaves route planning available', () async {
      final pending = Completer<List<Destination>>();
      when(repo.fetchDestinations).thenAnswer((_) => pending.future);
      final cubit = fixtureDashboard(repository: repo);
      addTearDown(cubit.close);
      final ready = cubit.stream.firstWhere(
        (s) => s.status == DashboardStatus.ready,
      );
      final loading = cubit.load();
      await ready;
      cubit.selectDeparture('Alder');
      cubit.selectDestination('Cedar');
      await cubit.search();
      pending.completeError(const Failure(FailureKind.server));
      await loading;
      await pumpEventQueue(times: 1);
      expect(cubit.state.journey, Journey(fixtureLegs.skip(1), 1200));
      expect(cubit.state.destinations, fixtureCities);
    });

    blocTest<DashboardCubit, DashboardState>(
      'emits empty when the service returns no flights',
      setUp: () => when(repo.fetchConnections).thenAnswer((_) async => []),
      build: () => fixtureDashboard(repository: repo),
      act: (cubit) => cubit.load(),
      expect: () => [
        const DashboardState.initial().copyWith(
          status: DashboardStatus.loading,
        ),
        const DashboardState.initial().copyWith(status: DashboardStatus.empty),
      ],
    );
  });

  group('dependency composition', () {
    test('GetIt can create separate Cubits and reset resources', () async {
      final services = GetIt.asNewInstance();
      addTearDown(services.reset);
      registerDependencies(services);
      final first = services<DashboardCubit>();
      final second = services<DashboardCubit>();
      expect(first, isNot(same(second)));
      await first.close();
      await second.close();
    });
  });

  group('selection', () {
    test(
      'validates selected cities, swaps them, and clears old results',
      () async {
        final cubit = fixtureDashboard(repository: repo);
        addTearDown(cubit.close);
        await cubit.load();
        cubit.selectDeparture('Alder');
        cubit.selectDestination('Unknown');
        expect(cubit.state.canSearch, isFalse);
        cubit.selectDestination('Alder');
        expect(cubit.state.canSearch, isFalse);
        cubit.selectDestination('Cedar');
        expect(cubit.state.canSearch, isTrue);
        await cubit.search();
        expect(cubit.state.journey?.totalPrice, 1200);
        cubit.swap();
        expect(cubit.state.departure, 'Cedar');
        expect(cubit.state.destination, 'Alder');
        expect(cubit.state.journey, isNull);
        await cubit.search();
        expect(cubit.state.journeyStatus, JourneyStatus.noRoute);
      },
    );
  });

  group('journey search', () {
    test(
      'retires duplicate and stale searches after selection changes',
      () async {
        final pending = Completer<Journey?>();
        var searches = 0;
        final cubit = fixtureDashboard(
          repository: repo,
          search: (_) {
            searches++;
            return pending.future;
          },
        );
        addTearDown(cubit.close);
        await cubit.load();
        cubit.selectDeparture('Alder');
        cubit.selectDestination('Cedar');
        final search = cubit.search();
        await cubit.search();
        expect(searches, 1);
        cubit.selectDestination('Brook');
        pending.complete(Journey(fixtureLegs.skip(1), 1200));
        await search;
        expect(cubit.state.journey, isNull);
        expect(cubit.state.journeyStatus, JourneyStatus.idle);
      },
    );

    test(
      'reports a failed search and retries using the loaded connections',
      () async {
        final reported = <FlutterErrorDetails>[];
        final originalHandler = FlutterError.onError;
        FlutterError.onError = reported.add;
        addTearDown(() => FlutterError.onError = originalHandler);

        var attempts = 0;
        final cubit = fixtureDashboard(
          repository: repo,
          search: (_) async {
            if (++attempts == 1) throw StateError('Calculation failed');
            return Journey(fixtureLegs.skip(1), 1200);
          },
        );
        addTearDown(cubit.close);
        await cubit.load();
        cubit.selectDeparture('Alder');
        cubit.selectDestination('Cedar');
        await cubit.search();
        expect(reported.single.exception, isA<StateError>());
        expect(cubit.state.journeyStatus, JourneyStatus.error);
        await cubit.search();
        expect(cubit.state.journey?.totalPrice, 1200);
        verify(repo.fetchConnections).called(1);
      },
    );

    test('emits searching then the exact cheapest ordered journey', () async {
      final cubit = fixtureDashboard(repository: repo);
      addTearDown(cubit.close);
      await cubit.load();
      cubit.selectDeparture('Alder');
      cubit.selectDestination('Cedar');
      final searchStates = cubit.stream
          .where((state) => state.journeyStatus != JourneyStatus.idle)
          .take(2)
          .toList();
      await cubit.search();
      final states = await searchStates;
      expect(states.map((state) => state.journeyStatus), [
        JourneyStatus.searching,
        JourneyStatus.found,
      ]);
      expect(states.first.canSearch, isFalse);
      expect(states.last.journey, Journey(fixtureLegs.skip(1), 1200));
    });
  });

  group('refresh and lifecycle', () {
    test(
      'refresh preserves only current cities and rejects stale search results',
      () async {
        final pending = Completer<Journey?>();
        final cubit = fixtureDashboard(
          repository: repo,
          search: (_) => pending.future,
        );
        addTearDown(cubit.close);
        await cubit.load();
        cubit.selectDeparture('Alder');
        cubit.selectDestination('Cedar');
        final search = cubit.search();
        when(repo.fetchConnections).thenAnswer((_) async => [fixtureLegs[1]]);
        await cubit.load();
        pending.complete(Journey(fixtureLegs.skip(1), 1200));
        await search;
        expect(cubit.state.departure, 'Alder');
        expect(cubit.state.destination, isNull);
        expect(cubit.state.journey, isNull);
      },
    );

    test('initial retry and failed refresh keep their intended data', () async {
      final cubit = fixtureDashboard(repository: repo);
      addTearDown(cubit.close);
      const failure = Failure(FailureKind.network);
      when(repo.fetchConnections).thenThrow(failure);
      await cubit.load();
      expect(cubit.state.status, DashboardStatus.error);
      when(repo.fetchConnections).thenAnswer((_) async => fixtureLegs);
      await cubit.load();
      cubit.selectDeparture('Alder');
      cubit.selectDestination('Cedar');
      await cubit.search();
      when(repo.fetchConnections).thenThrow(failure);
      await cubit.load();
      expect(cubit.state.status, DashboardStatus.ready);
      expect(cubit.state.failure, failure);
      expect(cubit.state.journey?.totalPrice, 1200);
    });

    test(
      'refresh completes before images and ignores stale metadata',
      () async {
        final older = Completer<List<Destination>>();
        final newer = Completer<List<Destination>>();
        var requests = 0;
        when(repo.fetchDestinations)
            .thenAnswer((_) => (++requests == 1 ? older : newer).future);
        final cubit = fixtureDashboard(repository: repo);
        addTearDown(cubit.close);

        await cubit.load().timeout(Duration.zero);
        final refresh = cubit.load();
        expect(cubit.state.refreshing, isTrue);
        await refresh.timeout(Duration.zero);
        expect(cubit.state.refreshing, isFalse);

        final firstImage = Destination(
          'Alder',
          image: Uri.parse('https://example.test/alder.svg'),
        );
        final accepted = cubit.stream.firstWhere(
          (state) => state.destinations.contains(firstImage),
        );
        newer.complete([firstImage]);
        await accepted;

        older.complete([
          Destination(
            'Alder',
            image: Uri.parse('https://example.test/old.svg'),
          ),
        ]);
        await pumpEventQueue(times: 1);
        expect(cubit.state.destinations.first, firstImage);

        when(repo.fetchDestinations)
            .thenAnswer((_) async => [const Destination('Brook')]);
        await cubit.load();
        await pumpEventQueue(times: 1);
        expect(cubit.state.destinations.first, firstImage);
      },
    );

    test('completion after disposal emits nothing', () async {
      final cubit = fixtureDashboard(repository: repo);
      final connections = Completer<List<FlightLeg>>();
      when(repo.fetchConnections).thenAnswer((_) => connections.future);
      final load = cubit.load();
      await cubit.close();
      connections.complete(fixtureLegs);
      await load;
      expect(cubit.state.status, DashboardStatus.loading);
    });
    test(
      'blocks search and duplicate loads until an in-flight refresh finishes',
      () async {
        final cubit = fixtureDashboard(repository: repo);
        addTearDown(cubit.close);
        await cubit.load();
        cubit.selectDeparture('Alder');
        cubit.selectDestination('Cedar');
        await cubit.search();
        final pending = Completer<List<FlightLeg>>();
        when(repo.fetchConnections).thenAnswer((_) => pending.future);

        final refresh = cubit.load();
        await cubit.load();
        await cubit.search();
        expect(cubit.state.canSearch, isFalse);
        expect(cubit.state.journey?.totalPrice, 1200);
        verify(repo.fetchConnections).called(2);

        pending.complete(fixtureLegs);
        await refresh;
        expect(cubit.state.departure, 'Alder');
        expect(cubit.state.destination, 'Cedar');
        expect(cubit.state.journey, isNull);
        expect(cubit.state.canSearch, isTrue);
      },
    );
  });
}
