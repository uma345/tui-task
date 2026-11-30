import 'package:flutter_test/flutter_test.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:tui_hub_mobility/features/dashboard/data/models/connection_model.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/flight_leg.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/geo_coordinate.dart';

import '../../../../fixtures/connection_json.dart';

void main() {
  test('maps a checked connection to the expected directed flight', () {
    final leg = ConnectionModel.fromJson(connectionJson()).toDomain();
    expect(
      leg,
      const FlightLeg(
        from: 'Alder',
        to: 'Bay',
        price: 22,
        origin: GeoCoordinate(5, 178),
        destination: GeoCoordinate(-12.5, -176.5),
      ),
    );
  });

  group('invalid connection payloads', () {
    final malformed = {
      'missing departure': connectionJson()..remove('from'),
      'blank departure': connectionJson()..['from'] = ' ',
      'numeric destination': connectionJson()..['to'] = 1,
      'negative price': connectionJson()..['price'] = -1,
      'fractional price': connectionJson()..['price'] = 2.5,
      'string price': connectionJson()..['price'] = '2',
      'missing coordinates': connectionJson()..remove('coordinates'),
      'coordinate list': connectionJson()..['coordinates'] = [],
      'missing endpoint': connectionJson()
        ..['coordinates'] = {
          'from': {'lat': 0, 'long': 0},
        },
    };
    for (final entry in malformed.entries) {
      test('rejects ${entry.key}', () {
        expect(
          () => ConnectionModel.fromJson(entry.value),
          throwsA(isA<CheckedFromJsonException>()),
        );
      });
    }

    for (final (description, latitude, longitude) in [
      ('latitude outside the range', 91, 20),
      ('longitude outside the range', 0, 181),
      ('NaN latitude', double.nan, 0),
      ('infinite longitude', 0, double.infinity),
      ('nonnumeric coordinates', '2', 0),
    ]) {
      test('rejects $description during deserialization', () {
        final payload = connectionJson()
          ..['coordinates'] = {
            'from': {'lat': latitude, 'long': longitude},
            'to': {'lat': 0, 'long': 0},
          };
        expect(
          () => ConnectionModel.fromJson(payload),
          throwsA(isA<CheckedFromJsonException>()),
        );
      });
    }
  });
}
