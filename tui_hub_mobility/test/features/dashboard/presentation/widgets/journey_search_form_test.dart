// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tui_hub_mobility/app/mobility_app.dart';

import '../../../../fixtures/dashboard_fixture.dart';
import '../../../../fixtures/journey_form_fixture.dart';

void main() {
  testWidgets('search eligibility follows autocomplete, edits and swapping', (
    tester,
  ) async {
    final cubit = fixtureDashboard();
    await tester.pumpWidget(
      MobilityApp(createDashboard: () => cubit, showTiles: false),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(searchButton).onPressed, isNull);

    await pickCity(tester, field: 'Departure', query: 'ald', city: 'Alder');
    expect(cubit.state.departure, 'Alder');
    await pickCity(tester, field: 'Destination', query: 'ald', city: 'Alder');
    expect(tester.widget<FilledButton>(searchButton).onPressed, isNull);
    expect(find.text('Choose two different cities.'), findsOneWidget);

    await pickCity(tester, field: 'Destination', query: 'ced', city: 'Cedar');
    expect(cubit.state.destination, 'Cedar');
    expect(tester.widget<FilledButton>(searchButton).onPressed, isNotNull);
    final destination = cityField('Destination');
    await tester.enterText(destination, 'Cedars');
    await tester.pumpAndSettle();
    expect(cubit.state.destination, isNull);
    expect(tester.widget<FilledButton>(searchButton).onPressed, isNull);

    await pickCity(tester, field: 'Destination', query: 'ced', city: 'Cedar');
    final swap = find.byTooltip('Swap departure and destination');
    await tester.ensureVisible(swap);
    await tester.tap(swap);
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(cityField('Departure')).controller?.text,
      'Cedar',
    );
    expect(tester.widget<TextField>(destination).controller?.text, 'Alder');
    await tester.ensureVisible(searchButton);
    await tester.tap(searchButton);
    await tester.pumpAndSettle();
    expect(find.text('No route connects Cedar to Alder.'), findsOneWidget);
  });

  testWidgets(
    'refresh dismisses removed city suggestions and keeps the draft',
    (tester) async {
      final source = RefreshingFixtureRepository();
      final cubit = fixtureDashboard(repository: source);
      await tester.pumpWidget(
        MobilityApp(createDashboard: () => cubit, showTiles: false),
      );
      await tester.pumpAndSettle();
      final departure = cityField('Departure');
      await tester.enterText(departure, 'Ced');
      await tester.pumpAndSettle();
      final staleOption = citySuggestion('Cedar');
      expect(staleOption, findsOneWidget);

      final refresh = cubit.load();
      source.refreshed.complete([fixtureLegs[1]]);
      await refresh;
      await tester.pumpAndSettle();

      expect(staleOption, findsNothing);
      expect(tester.widget<TextField>(departure).controller?.text, 'Ced');
      await pickCity(tester, field: 'Departure', query: 'Bro', city: 'Brook');
      expect(cubit.state.departure, 'Brook');
    },
  );
}
