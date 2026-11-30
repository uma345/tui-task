import 'package:equatable/equatable.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/geo_coordinate.dart';

class FlightLeg extends Equatable {
  const FlightLeg({
    required this.from,
    required this.to,
    required this.price,
    required this.origin,
    required this.destination,
  });

  final String from;
  final String to;
  final int price;
  final GeoCoordinate origin;
  final GeoCoordinate destination;

  @override
  List<Object> get props => [from, to, price, origin, destination];
}
