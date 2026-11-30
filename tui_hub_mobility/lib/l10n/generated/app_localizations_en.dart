// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get title => 'TUI Mobility Hub';

  @override
  String get headline => 'Where to next?';

  @override
  String get intro =>
      'Compare direct and connecting flights to find the lowest total price.';

  @override
  String get plan => 'Plan your journey';

  @override
  String get departure => 'Departure';

  @override
  String get destination => 'Destination';

  @override
  String get swap => 'Swap departure and destination';

  @override
  String get search => 'Find cheapest journey';

  @override
  String get explore => 'Explore destinations';

  @override
  String chooseCity(String city) {
    return 'Select $city as destination';
  }

  @override
  String get load => 'Loading flight connections…';

  @override
  String get refresh => 'Refresh flight connections';

  @override
  String get refreshing => 'Refreshing flight connections…';

  @override
  String get searching => 'Finding the cheapest journey…';

  @override
  String get empty => 'No flight connections are available yet.';

  @override
  String get sameCity => 'Choose two different cities.';

  @override
  String noRoute(String from, String to) {
    return 'No route connects $from to $to.';
  }

  @override
  String get retryLoad => 'Retry loading flights';

  @override
  String get retrySearch => 'Retry route search';

  @override
  String get network => 'Could not reach the flight service.';

  @override
  String get timeout => 'The flight service took too long to respond.';

  @override
  String get unauthorized => 'Access to the flight service was denied.';

  @override
  String get server => 'The flight service returned a server error.';

  @override
  String get requestFailed => 'The flight service rejected the request.';

  @override
  String get malformed => 'The flight service returned invalid data.';

  @override
  String get routeFailed => 'The journey could not be calculated.';

  @override
  String get total => 'Total price';

  @override
  String journey(String from, String to) {
    return '$from → $to';
  }

  @override
  String flights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count flights',
      one: '$count flight',
    );
    return '$_temp0';
  }

  @override
  String stops(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stops',
      one: '$count stop',
      zero: 'Nonstop',
    );
    return '$_temp0';
  }

  @override
  String get itinerary => 'Flight itinerary';

  @override
  String price(int amount) {
    final intl.NumberFormat amountNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String amountString = amountNumberFormat.format(amount);

    return '$amountString';
  }

  @override
  String legPrice(String price) {
    return 'Flight price $price';
  }

  @override
  String get map => 'Route map';

  @override
  String get openMap => 'Open fullscreen map';

  @override
  String mapDeparture(String city) {
    return 'Departure from $city';
  }

  @override
  String mapStop(String city) {
    return 'Stop in $city';
  }

  @override
  String mapArrival(String city) {
    return 'Arrival in $city';
  }

  @override
  String get mapAttribution => '© OpenStreetMap contributors';

  @override
  String get linkFailed => 'Could not open the attribution link.';
}
