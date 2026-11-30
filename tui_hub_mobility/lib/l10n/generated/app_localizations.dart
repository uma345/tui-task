// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'TUI Mobility Hub'**
  String get title;

  /// No description provided for @headline.
  ///
  /// In en, this message translates to:
  /// **'Where to next?'**
  String get headline;

  /// No description provided for @intro.
  ///
  /// In en, this message translates to:
  /// **'Compare direct and connecting flights to find the lowest total price.'**
  String get intro;

  /// No description provided for @plan.
  ///
  /// In en, this message translates to:
  /// **'Plan your journey'**
  String get plan;

  /// No description provided for @departure.
  ///
  /// In en, this message translates to:
  /// **'Departure'**
  String get departure;

  /// No description provided for @destination.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get destination;

  /// No description provided for @swap.
  ///
  /// In en, this message translates to:
  /// **'Swap departure and destination'**
  String get swap;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Find cheapest journey'**
  String get search;

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore destinations'**
  String get explore;

  /// No description provided for @chooseCity.
  ///
  /// In en, this message translates to:
  /// **'Select {city} as destination'**
  String chooseCity(String city);

  /// No description provided for @load.
  ///
  /// In en, this message translates to:
  /// **'Loading flight connections…'**
  String get load;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh flight connections'**
  String get refresh;

  /// No description provided for @refreshing.
  ///
  /// In en, this message translates to:
  /// **'Refreshing flight connections…'**
  String get refreshing;

  /// No description provided for @searching.
  ///
  /// In en, this message translates to:
  /// **'Finding the cheapest journey…'**
  String get searching;

  /// No description provided for @empty.
  ///
  /// In en, this message translates to:
  /// **'No flight connections are available yet.'**
  String get empty;

  /// No description provided for @sameCity.
  ///
  /// In en, this message translates to:
  /// **'Choose two different cities.'**
  String get sameCity;

  /// No description provided for @noRoute.
  ///
  /// In en, this message translates to:
  /// **'No route connects {from} to {to}.'**
  String noRoute(String from, String to);

  /// No description provided for @retryLoad.
  ///
  /// In en, this message translates to:
  /// **'Retry loading flights'**
  String get retryLoad;

  /// No description provided for @retrySearch.
  ///
  /// In en, this message translates to:
  /// **'Retry route search'**
  String get retrySearch;

  /// No description provided for @network.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the flight service.'**
  String get network;

  /// No description provided for @timeout.
  ///
  /// In en, this message translates to:
  /// **'The flight service took too long to respond.'**
  String get timeout;

  /// No description provided for @unauthorized.
  ///
  /// In en, this message translates to:
  /// **'Access to the flight service was denied.'**
  String get unauthorized;

  /// No description provided for @server.
  ///
  /// In en, this message translates to:
  /// **'The flight service returned a server error.'**
  String get server;

  /// No description provided for @requestFailed.
  ///
  /// In en, this message translates to:
  /// **'The flight service rejected the request.'**
  String get requestFailed;

  /// No description provided for @malformed.
  ///
  /// In en, this message translates to:
  /// **'The flight service returned invalid data.'**
  String get malformed;

  /// No description provided for @routeFailed.
  ///
  /// In en, this message translates to:
  /// **'The journey could not be calculated.'**
  String get routeFailed;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total price'**
  String get total;

  /// No description provided for @journey.
  ///
  /// In en, this message translates to:
  /// **'{from} → {to}'**
  String journey(String from, String to);

  /// No description provided for @flights.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {{count} flight} other {{count} flights}}'**
  String flights(int count);

  /// No description provided for @stops.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0 {Nonstop} one {{count} stop} other {{count} stops}}'**
  String stops(int count);

  /// No description provided for @itinerary.
  ///
  /// In en, this message translates to:
  /// **'Flight itinerary'**
  String get itinerary;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'{amount}'**
  String price(int amount);

  /// No description provided for @legPrice.
  ///
  /// In en, this message translates to:
  /// **'Flight price {price}'**
  String legPrice(String price);

  /// No description provided for @map.
  ///
  /// In en, this message translates to:
  /// **'Route map'**
  String get map;

  /// No description provided for @openMap.
  ///
  /// In en, this message translates to:
  /// **'Open fullscreen map'**
  String get openMap;

  /// No description provided for @mapDeparture.
  ///
  /// In en, this message translates to:
  /// **'Departure from {city}'**
  String mapDeparture(String city);

  /// No description provided for @mapStop.
  ///
  /// In en, this message translates to:
  /// **'Stop in {city}'**
  String mapStop(String city);

  /// No description provided for @mapArrival.
  ///
  /// In en, this message translates to:
  /// **'Arrival in {city}'**
  String mapArrival(String city);

  /// No description provided for @mapAttribution.
  ///
  /// In en, this message translates to:
  /// **'© OpenStreetMap contributors'**
  String get mapAttribution;

  /// No description provided for @linkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the attribution link.'**
  String get linkFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
