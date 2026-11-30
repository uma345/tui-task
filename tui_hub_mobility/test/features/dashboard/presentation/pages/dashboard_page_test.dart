import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tui_hub_mobility/app/mobility_app.dart';
import 'package:tui_hub_mobility/core/errors/failure.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/flight_leg.dart';

import '../../../../fixtures/dashboard_fixture.dart';
import '../../../../fixtures/journey_form_fixture.dart';

class _LoadingRepository extends FixtureRepository {
  final pending = Completer<List<FlightLeg>>();

  @override
  Future<List<FlightLeg>> fetchConnections() => pending.future;
}

class _FailingRepository extends FixtureRepository {
  _FailingRepository(this.kind);
  final FailureKind kind;

  @override
  Future<List<FlightLeg>> fetchConnections() async => throw Failure(kind);
}

class _RetryRepository extends FixtureRepository {
  int loads = 0;

  @override
  Future<List<FlightLeg>> fetchConnections() async {
    if (++loads == 1) {
      throw const Failure(FailureKind.network);
    }
    return fixtureLegs;
  }
}

void main() {
  testWidgets('loading and empty data stay visible and refreshable', (
    tester,
  ) async {
    final source = _LoadingRepository();
    await tester.pumpWidget(
      MobilityApp(
        createDashboard: () => fixtureDashboard(repository: source),
        showTiles: false,
      ),
    );
    expect(find.text('Loading flight connections…'), findsOneWidget);
    source.pending.complete([]);
    await tester.pumpAndSettle();
    expect(
      find.text('No flight connections are available yet.'),
      findsOneWidget,
    );
    expect(find.byType(RefreshIndicator), findsOneWidget);
  });

  testWidgets('pull-to-refresh loads new flights and preserves search fields', (
    tester,
  ) async {
    final source = RefreshingFixtureRepository();
    final cubit = fixtureDashboard(repository: source);
    await tester.pumpWidget(
      MobilityApp(createDashboard: () => cubit, showTiles: false),
    );
    await tester.pumpAndSettle();
    cubit.selectDeparture('Alder');
    await tester.pumpAndSettle();

    await tester.fling(find.text('Where to next?'), const Offset(0, 380), 1000);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(source.loads, 2);
    expect(cubit.state.refreshing, isTrue);
    expect(cubit.state.departure, 'Alder');

    source.refreshed.complete([fixtureLegs[1]]);
    await tester.pumpAndSettle();
    expect(cubit.state.refreshing, isFalse);
    expect(cubit.state.departure, 'Alder');
    expect(cubit.state.hasCity('Cedar'), isFalse);
  });

  for (final (kind, text, retryable) in [
    (FailureKind.network, 'Could not reach the flight service.', true),
    (FailureKind.malformed, 'The flight service returned invalid data.', false),
    (
      FailureKind.unauthorized,
      'Access to the flight service was denied.',
      false,
    ),
  ]) {
    testWidgets('shows a tailored ${kind.name} error', (tester) async {
      await tester.pumpWidget(
        MobilityApp(
          createDashboard: () =>
              fixtureDashboard(repository: _FailingRepository(kind)),
          showTiles: false,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(text), findsOneWidget);
      expect(
        find.text('Retry loading flights'),
        retryable ? findsOneWidget : findsNothing,
      );
    });
  }

  testWidgets(
    'shows total, stop count, individual prices, and ordered flight legs',
    (tester) async {
      final cubit = fixtureDashboard();
      await tester.pumpWidget(
        MobilityApp(createDashboard: () => cubit, showTiles: false),
      );
      await tester.pumpAndSettle();
      cubit.selectDeparture('Alder');
      cubit.selectDestination('Cedar');
      await tester.pumpAndSettle();
      await tester.ensureVisible(searchButton);
      await tester.tap(searchButton);
      await tester.pumpAndSettle();

      expect(find.text('1,200'), findsOneWidget);
      expect(find.text('2 flights'), findsOneWidget);
      expect(find.text('1 stop'), findsOneWidget);
      expect(find.text('Flight price 700'), findsOneWidget);
      expect(find.text('Flight price 500'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Alder → Brook')).dy,
        lessThan(tester.getTopLeft(find.text('Brook → Cedar')).dy),
      );
    },
  );
  testWidgets('retry reloads flights after a recoverable network failure', (
    tester,
  ) async {
    final repository = _RetryRepository();
    await tester.pumpWidget(
      MobilityApp(
        createDashboard: () => fixtureDashboard(repository: repository),
        showTiles: false,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Retry loading flights'));
    await tester.pumpAndSettle();
    expect(find.text('Plan your journey'), findsOneWidget);
    expect(repository.loads, 2);
  });
}
