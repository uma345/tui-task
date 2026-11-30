// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get title => 'TUI Mobility Hub';

  @override
  String get headline => 'Wohin als Nächstes?';

  @override
  String get intro =>
      'Vergleiche Direkt- und Umsteigeflüge und finde den niedrigsten Gesamtpreis.';

  @override
  String get plan => 'Reise planen';

  @override
  String get departure => 'Abflugort';

  @override
  String get destination => 'Zielort';

  @override
  String get swap => 'Abflugort und Zielort tauschen';

  @override
  String get search => 'Günstigste Reise finden';

  @override
  String get explore => 'Reiseziele entdecken';

  @override
  String chooseCity(String city) {
    return '$city als Zielort auswählen';
  }

  @override
  String get load => 'Flugverbindungen werden geladen…';

  @override
  String get refresh => 'Flugverbindungen aktualisieren';

  @override
  String get refreshing => 'Flugverbindungen werden aktualisiert…';

  @override
  String get searching => 'Günstigste Reise wird gesucht…';

  @override
  String get empty => 'Derzeit sind keine Flugverbindungen verfügbar.';

  @override
  String get sameCity => 'Wähle zwei verschiedene Städte.';

  @override
  String noRoute(String from, String to) {
    return 'Es gibt keine Verbindung von $from nach $to.';
  }

  @override
  String get retryLoad => 'Flüge erneut laden';

  @override
  String get retrySearch => 'Verbindung erneut suchen';

  @override
  String get network => 'Der Flugdienst ist nicht erreichbar.';

  @override
  String get timeout =>
      'Der Flugdienst hat zu lange für eine Antwort benötigt.';

  @override
  String get unauthorized => 'Der Zugriff auf den Flugdienst wurde verweigert.';

  @override
  String get server => 'Der Flugdienst hat einen Serverfehler gemeldet.';

  @override
  String get requestFailed => 'Der Flugdienst hat die Anfrage abgelehnt.';

  @override
  String get malformed => 'Der Flugdienst hat ungültige Daten geliefert.';

  @override
  String get routeFailed => 'Die Reise konnte nicht berechnet werden.';

  @override
  String get total => 'Gesamtpreis';

  @override
  String journey(String from, String to) {
    return '$from → $to';
  }

  @override
  String flights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Flüge',
      one: '$count Flug',
    );
    return '$_temp0';
  }

  @override
  String stops(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zwischenstopps',
      one: '$count Zwischenstopp',
      zero: 'Ohne Zwischenstopp',
    );
    return '$_temp0';
  }

  @override
  String get itinerary => 'Flugverlauf';

  @override
  String price(int amount) {
    final intl.NumberFormat amountNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String amountString = amountNumberFormat.format(amount);

    return '$amountString';
  }

  @override
  String legPrice(String price) {
    return 'Flugpreis $price';
  }

  @override
  String get map => 'Streckenkarte';

  @override
  String get openMap => 'Karte im Vollbild öffnen';

  @override
  String mapDeparture(String city) {
    return 'Abflug in $city';
  }

  @override
  String mapStop(String city) {
    return 'Zwischenstopp in $city';
  }

  @override
  String mapArrival(String city) {
    return 'Ankunft in $city';
  }

  @override
  String get mapAttribution => '© OpenStreetMap-Mitwirkende';

  @override
  String get linkFailed =>
      'Der Link zum Kartennachweis konnte nicht geöffnet werden.';
}
