import 'package:equatable/equatable.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/flight_leg.dart';

class Journey extends Equatable {
  Journey(Iterable<FlightLeg> legs, this.totalPrice)
    : legs = List.unmodifiable(legs);

  final List<FlightLeg> legs;
  final int totalPrice;

  int get stops => legs.isEmpty ? 0 : legs.length - 1;

  @override
  List<Object> get props => [legs, totalPrice];
}
