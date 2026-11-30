import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tui_hub_mobility/core/errors/failure.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/destination.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/flight_leg.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/journey.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/usecases/calculate_journey.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/usecases/fetch_connections.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/usecases/fetch_destinations.dart';
import 'package:tui_hub_mobility/features/dashboard/presentation/cubit/dashboard_state.dart';

typedef JourneySearch = Future<Journey?> Function(JourneyQuery);

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this._fetchConnections, this._fetchDestinations, this._search)
    : super(const DashboardState.initial());

  final FetchConnections _fetchConnections;
  final FetchDestinations _fetchDestinations;
  final JourneySearch _search;
  List<FlightLeg> _connections = const [];
  int _searchVersion = 0;
  int _loadVersion = 0;

  Future<void> load() async {
    if (isClosed ||
        state.status == DashboardStatus.loading ||
        state.refreshing) {
      return;
    }

    final hasData = state.status == DashboardStatus.ready;
    final version = ++_loadVersion;
    _searchVersion++;
    final journeyStatus = state.journey == null
        ? JourneyStatus.idle
        : JourneyStatus.found;
    emit(
      state.copyWith(
        status: hasData ? DashboardStatus.ready : DashboardStatus.loading,
        refreshing: hasData,
        journeyStatus: journeyStatus,
        clearFailure: true,
      ),
    );

    try {
      final connections = await _fetchConnections();
      if (isClosed || version != _loadVersion) return;

      _connections = List.unmodifiable(connections);
      final cityNames = <String>{};
      for (final flight in connections) {
        cityNames.add(flight.from);
        cityNames.add(flight.to);
      }
      final cities = cityNames.toList()..sort();
      final previousMetadata = {
        for (final destination in state.destinations)
          destination.name: destination,
      };
      final destinations = [
        for (final city in cities) previousMetadata[city] ?? Destination(city),
      ];

      final status = cities.isEmpty
          ? DashboardStatus.empty
          : DashboardStatus.ready;
      emit(
        state.copyWith(
          status: status,
          refreshing: false,
          destinations: destinations,
          clearDeparture: !cityNames.contains(state.departure),
          clearDestination: !cityNames.contains(state.destination),
          clearJourney: true,
          journeyStatus: JourneyStatus.idle,
        ),
      );
      if (cities.isNotEmpty) unawaited(_loadMetadata(version));
    } on Failure catch (failure) {
      if (isClosed || version != _loadVersion) return;
      emit(
        state.copyWith(
          status: hasData ? DashboardStatus.ready : DashboardStatus.error,
          refreshing: false,
          failure: failure,
        ),
      );
    }
  }

  Future<void> _loadMetadata(int version) async {
    try {
      final catalog = await _fetchDestinations();
      if (isClosed || version != _loadVersion) return;
      final images = {
        for (final destination in catalog) destination.name: destination,
      };
      final destinations = state.destinations
          .map((destination) => images[destination.name] ?? destination)
          .toList();
      emit(state.copyWith(destinations: destinations));
    } on Failure {
      // Flight endpoints already provide a usable list of cities.
    }
  }

  void selectDeparture(String? city) => _select(city, state.destination);
  void selectDestination(String? city) => _select(state.departure, city);
  void swap() => _select(state.destination, state.departure);

  void _select(String? departure, String? destination) {
    if (isClosed) return;
    final validDeparture = state.hasCity(departure) ? departure : null;
    final validDestination = state.hasCity(destination) ? destination : null;
    if (validDeparture == state.departure &&
        validDestination == state.destination) {
      return;
    }
    _searchVersion++;
    emit(
      state.copyWith(
        departure: validDeparture,
        destination: validDestination,
        clearDeparture: validDeparture == null,
        clearDestination: validDestination == null,
        clearJourney: true,
        journeyStatus: JourneyStatus.idle,
      ),
    );
  }

  Future<void> search() async {
    final from = state.departure;
    final to = state.destination;
    if (isClosed || !state.canSearch || from == null || to == null) return;
    final version = ++_searchVersion;
    emit(
      state.copyWith(
        journeyStatus: JourneyStatus.searching,
        clearJourney: true,
      ),
    );

    try {
      final journey = await _search((
        connections: _connections,
        from: from,
        to: to,
      ));
      if (isClosed || version != _searchVersion) return;
      final status = journey == null
          ? JourneyStatus.noRoute
          : JourneyStatus.found;
      emit(state.copyWith(journeyStatus: status, journey: journey));
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'journey calculation',
        ),
      );
      if (isClosed || version != _searchVersion) return;
      emit(state.copyWith(journeyStatus: JourneyStatus.error));
    }
  }
}
