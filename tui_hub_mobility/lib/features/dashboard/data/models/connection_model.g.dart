// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connection_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConnectionModel _$ConnectionModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ConnectionModel', json, ($checkedConvert) {
      final val = ConnectionModel(
        from: $checkedConvert('from', (v) => parseCityName(v as String)),
        to: $checkedConvert('to', (v) => parseCityName(v as String)),
        price: $checkedConvert('price', (v) => _parsePrice(v)),
        coordinates: $checkedConvert(
          'coordinates',
          (v) => ConnectionCoordinates.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

ConnectionCoordinates _$ConnectionCoordinatesFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ConnectionCoordinates', json, ($checkedConvert) {
  final val = ConnectionCoordinates(
    from: $checkedConvert(
      'from',
      (v) => CoordinateModel.fromJson(v as Map<String, dynamic>),
    ),
    to: $checkedConvert(
      'to',
      (v) => CoordinateModel.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

CoordinateModel _$CoordinateModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CoordinateModel', json, ($checkedConvert) {
      final val = CoordinateModel(
        lat: $checkedConvert('lat', (v) => _parseLatitude(v as num)),
        long: $checkedConvert('long', (v) => _parseLongitude(v as num)),
      );
      return val;
    });
