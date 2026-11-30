import 'package:equatable/equatable.dart';

class GeoCoordinate extends Equatable {
  const GeoCoordinate(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  @override
  List<Object> get props => [latitude, longitude];
}
