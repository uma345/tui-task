import 'package:equatable/equatable.dart';
import 'package:tui_hub_mobility/core/errors/failure.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/destination.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/journey.dart';

enum DashboardStatus { initial, loading, ready, empty, error }

enum JourneyStatus { idle, searching, found, noRoute, error }

class DashboardState extends Equatable {
  const DashboardState._({
    this.status = DashboardStatus.initial,
    this.journeyStatus = JourneyStatus.idle,
    this.destinations = const [],
    this.departure,
    this.destination,
    this.journey,
    this.failure,
    this.refreshing = false,
  });

  const DashboardState.initial() : this._();

  final DashboardStatus status;
  final JourneyStatus journeyStatus;
  final List<Destination> destinations;
  final String? departure;
  final String? destination;
  final Journey? journey;
  final Failure? failure;
  final bool refreshing;

  bool hasCity(String? city) => destinations.any((item) => item.name == city);

  bool get canSearch =>
      status == DashboardStatus.ready &&
      !refreshing &&
      journeyStatus != JourneyStatus.searching &&
      departure != destination &&
      hasCity(departure) &&
      hasCity(destination);

  DashboardState copyWith({
    DashboardStatus? status,
    JourneyStatus? journeyStatus,
    List<Destination>? destinations,
    String? departure,
    String? destination,
    Journey? journey,
    Failure? failure,
    bool clearDeparture = false,
    bool clearDestination = false,
    bool clearJourney = false,
    bool clearFailure = false,
    bool? refreshing,
  }) => DashboardState._(
    status: status ?? this.status,
    journeyStatus: journeyStatus ?? this.journeyStatus,
    destinations: destinations == null
        ? this.destinations
        : List.unmodifiable(destinations),
    departure: clearDeparture ? null : departure ?? this.departure,
    destination: clearDestination ? null : destination ?? this.destination,
    journey: clearJourney ? null : journey ?? this.journey,
    failure: clearFailure ? null : failure ?? this.failure,
    refreshing: refreshing ?? this.refreshing,
  );

  @override
  List<Object?> get props => [
    status,
    journeyStatus,
    destinations,
    departure,
    destination,
    journey,
    failure,
    refreshing,
  ];
}
