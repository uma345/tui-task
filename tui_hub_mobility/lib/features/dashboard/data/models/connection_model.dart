import 'package:json_annotation/json_annotation.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/flight_leg.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/geo_coordinate.dart';

part 'connection_model.g.dart';

String parseCityName(String value) {
  final name = value.trim();
  if (name.isEmpty) throw const FormatException('City name is empty');
  return name;
}

int _parsePrice(Object? value) {
  if (value is! int || value < 0) {
    throw const FormatException('Price must be a nonnegative integer');
  }
  return value;
}

@JsonSerializable(checked: true, createToJson: false)
class ConnectionModel {
  const ConnectionModel({
    required this.from,
    required this.to,
    required this.price,
    required this.coordinates,
  });

  factory ConnectionModel.fromJson(Map<String, dynamic> json) =>
      _$ConnectionModelFromJson(json);

  @JsonKey(fromJson: parseCityName)
  final String from;
  @JsonKey(fromJson: parseCityName)
  final String to;
  @JsonKey(fromJson: _parsePrice)
  final int price;
  final ConnectionCoordinates coordinates;

  FlightLeg toDomain() => FlightLeg(
    from: from,
    to: to,
    price: price,
    origin: coordinates.from.toDomain(),
    destination: coordinates.to.toDomain(),
  );
}

@JsonSerializable(checked: true, createToJson: false)
class ConnectionCoordinates {
  const ConnectionCoordinates({required this.from, required this.to});

  factory ConnectionCoordinates.fromJson(Map<String, dynamic> json) =>
      _$ConnectionCoordinatesFromJson(json);

  final CoordinateModel from;
  final CoordinateModel to;
}

@JsonSerializable(checked: true, createToJson: false)
class CoordinateModel {
  const CoordinateModel({required this.lat, required this.long});

  factory CoordinateModel.fromJson(Map<String, dynamic> json) =>
      _$CoordinateModelFromJson(json);

  @JsonKey(fromJson: _parseLatitude)
  final double lat;
  @JsonKey(fromJson: _parseLongitude)
  final double long;

  GeoCoordinate toDomain() => GeoCoordinate(lat, long);
}

double _parseLatitude(num value) => _parseCoordinate(value, 90);
double _parseLongitude(num value) => _parseCoordinate(value, 180);

double _parseCoordinate(num value, int limit) {
  if (!value.isFinite || value.abs() > limit) {
    throw const FormatException('Coordinate is out of range');
  }
  return value.toDouble();
}
