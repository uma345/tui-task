// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tui_hub_mobility/app/mobility_app.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/flight_leg.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/geo_coordinate.dart';

import '../../../../fixtures/dashboard_fixture.dart';

class _ThreeLegRepository extends FixtureRepository {
  @override
  Future<List<FlightLeg>> fetchConnections() async => [
    ...fixtureLegs,
    const FlightLeg(
      from: 'Cedar',
      to: 'Dune',
      price: 25,
      origin: GeoCoordinate(28, -172),
      destination: GeoCoordinate(32, -168),
    ),
  ];
}

void main() {
  testWidgets('German dark theme fits a 320px screen with 2× text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 700);
    tester.platformDispatcher.localesTestValue = const [Locale('de')];
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final cubit = fixtureDashboard(repository: _ThreeLegRepository());
    await tester.pumpWidget(
      MobilityApp(createDashboard: () => cubit, showTiles: false),
    );
    await tester.pumpAndSettle();
    expect(find.text('Reise planen'), findsOneWidget);
    final header = tester.element(find.text('Reise planen'));
    expect(Theme.of(header).brightness, Brightness.dark);
    expect(Theme.of(header).useMaterial3, isTrue);

    cubit.selectDeparture('Alder');
    cubit.selectDestination('Cedar');
    await cubit.search();
    await tester.pumpAndSettle();
    expect(find.text('1.200'), findsOneWidget);
    expect(find.text('1 Zwischenstopp'), findsOneWidget);

    cubit.selectDestination('Dune');
    await cubit.search();
    await tester.pumpAndSettle();
    expect(find.text('1.225'), findsOneWidget);
    expect(find.text('3 Flüge'), findsOneWidget);
    expect(find.text('2 Zwischenstopps'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
