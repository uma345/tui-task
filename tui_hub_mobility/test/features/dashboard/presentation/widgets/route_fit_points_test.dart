import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:tui_hub_mobility/features/dashboard/presentation/widgets/journey_map.dart';

void main() {
  group('route camera longitudes', () {
    for (final (description, source, expected) in [
      ('leaves ordinary routes in place', [-10.0, 25.0], [-10.0, 25.0]),
      ('unwraps east to west', [178.0, -176.0], [178.0, 184.0]),
      ('unwraps west to east', [-178.0, 176.0], [-178.0, -184.0]),
      (
        'fits a connecting journey across the seam',
        [175.0, -177.0, -177.0, -172.0],
        [175.0, 183.0, 183.0, 188.0],
      ),
      (
        'keeps the direction of an exact half-world span',
        [-10.0, 170.0],
        [-10.0, 170.0],
      ),
    ]) {
      test(description, () {
        final points = [
          for (var i = 0; i < source.length; i++)
            LatLng(i.toDouble(), source[i]),
        ];
        final fitted = routeFitPoints(points);
        expect(fitted.map((point) => point.longitude), expected);
        expect(
          fitted.map((point) => point.latitude),
          points.map((point) => point.latitude),
        );
      });
    }
  });
}
