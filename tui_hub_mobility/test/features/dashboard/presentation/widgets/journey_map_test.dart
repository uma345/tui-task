// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:tui_hub_mobility/app/mobility_app.dart';
import 'package:tui_hub_mobility/features/dashboard/presentation/pages/journey_map_page.dart';

import '../../../../fixtures/dashboard_fixture.dart';
import '../../../../fixtures/journey_form_fixture.dart';

void main() {
  testWidgets(
    'plots each leg and stop and opens a fullscreen map with attribution',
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

      final layer = tester.widget<PolylineLayer<Object>>(
        find.byType(PolylineLayer<Object>),
      );
      expect(layer.polylines.map((line) => line.points), [
        [const LatLng(24, 175), const LatLng(26, -177)],
        [const LatLng(26, -177), const LatLng(28, -172)],
      ]);
      final markers = tester.widget<MarkerLayer>(find.byType(MarkerLayer));
      expect(markers.markers.map((marker) => marker.point), const [
        LatLng(24, 175),
        LatLng(26, -177),
        LatLng(28, -172),
      ]);
      for (final label in [
        'Departure from Alder',
        'Stop in Brook',
        'Arrival in Cedar',
      ]) {
        expect(find.byTooltip(label), findsOneWidget);
      }
      final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
      final fitted = map.options.initialCameraFit! as FitCoordinates;
      expect(fitted.coordinates.map((p) => p.longitude), [175, 183, 183, 188]);
      expect(find.byType(TileLayer), findsNothing);

      final open = find.byTooltip('Open fullscreen map');
      await tester.ensureVisible(open);
      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(find.byType(JourneyMapPage), findsOneWidget);
      final attribution = find.widgetWithText(
        TextButton,
        '© OpenStreetMap contributors',
      );
      expect(tester.widget<TextButton>(attribution).onPressed, isNotNull);
      expect(attribution.hitTestable(), findsOneWidget);
    },
  );
}
