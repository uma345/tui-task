import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tui_hub_mobility/app/mobility_app.dart';
import 'package:tui_hub_mobility/features/dashboard/presentation/pages/journey_map_page.dart';

import '../test/fixtures/dashboard_fixture.dart';
import '../test/fixtures/journey_form_fixture.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('plans the cheapest connecting journey and opens the map', (
    tester,
  ) async {
    await tester.pumpWidget(
      MobilityApp(createDashboard: fixtureDashboard, showTiles: false),
    );
    await tester.pumpAndSettle();

    await pickCity(tester, field: 'Departure', query: 'ald', city: 'Alder');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await pickCity(tester, field: 'Destination', query: 'ced', city: 'Cedar');

    final search = searchButton;
    await tester.ensureVisible(search);
    await tester.tap(search);
    await tester.pumpAndSettle();

    expect(find.text('1,200'), findsOneWidget);
    expect(find.text('Flight price 700'), findsOneWidget);
    expect(find.text('Flight price 500'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Alder → Brook')).dy,
      lessThan(tester.getTopLeft(find.text('Brook → Cedar')).dy),
    );
    expect(find.byType(FlutterMap), findsOneWidget);
    expect(find.byType(TileLayer), findsNothing);

    final open = find.byTooltip('Open fullscreen map');
    await tester.ensureVisible(open);
    await tester.tap(open);
    await tester.pumpAndSettle();
    expect(find.byType(JourneyMapPage), findsOneWidget);
    expect(
      find.text('© OpenStreetMap contributors').hitTestable(),
      findsOneWidget,
    );
  });
}
