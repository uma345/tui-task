import 'package:flutter_test/flutter_test.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:tui_hub_mobility/features/dashboard/data/models/destination_model.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/destination.dart';

void main() {
  final base = Uri.parse('http://fixture.test:9000');
  test('trims city and image metadata and resolves relative image URLs', () {
    final metadata = DestinationModel.fromJson({
      'name': ' Alder ',
      'imageUrl': ' /assets/alder.svg ',
    });
    expect(
      metadata.toDomain(base),
      Destination('Alder', image: base.resolve('/assets/alder.svg')),
    );
  });

  for (final url in [
    null,
    5,
    ' ',
    'file:///local.svg',
    'http://[broken/asset.svg',
  ]) {
    test('handles absent or unusable image metadata ($url)', () {
      final metadata = DestinationModel.fromJson({
        'name': 'Alder',
        'imageUrl': url,
      });
      expect(metadata.toDomain(base), const Destination('Alder'));
    });
  }

  test('rejects metadata with missing or empty city names', () {
    expect(
      () => DestinationModel.fromJson({}),
      throwsA(isA<CheckedFromJsonException>()),
    );
    expect(
      () => DestinationModel.fromJson({'name': ' '}),
      throwsA(isA<CheckedFromJsonException>()),
    );
  });
}
