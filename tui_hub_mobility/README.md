# TUI Mobility Hub

A Flutter flight planner that finds the cheapest journey between two cities using the supplied flight connections. It compares direct and connecting flights, then shows the itinerary, individual fares, total price, and an interactive route map.

## Features

- Swipe through API-illustrated destinations and select a card to prefill the destination. Autocomplete and city swapping help you compare routes.
- See flight legs in order, along with stops and prices. Pan, zoom, or open the route map fullscreen.
- Get clear loading, empty, error, and no-route states. Pull to refresh, or retry a failed load or search.
- Use English or German on responsive layouts with system light and dark themes, accessible controls, and support for larger text.

## Technology stack

Flutter and Dart, bundled Material 3, Cubit and Equatable, GetIt, Dio and Retrofit, json_serializable, flutter_svg, flutter_map and latlong2, url_launcher, and Flutter localization with intl. Tests use flutter_test, bloc_test, mocktail, and integration_test.

## Run locally

Use Flutter 3.50.1 and Dart 3.14.0, or a compatible stable release. Android requires the Android SDK. iOS requires Xcode and an installed simulator runtime.

Start the supplied backend from this project's parent directory.

```sh
cd 'TUI Challenge/api'
python3 simple_server.py
```

In the Flutter project, run `flutter pub get` and choose a target from `flutter devices`.

| Target | Command | API address |
| --- | --- | --- |
| Android emulator | `flutter run -d <android-id>` | `http://10.0.2.2:8000` by default |
| iOS simulator | `flutter run -d <simulator-id>` | `http://localhost:8000` by default |
| Chrome | `flutter run -d chrome` | `http://localhost:8000` by default |
| Physical device | `flutter run -d <device-id> --dart-define=API_BASE_URL=http://<computer-lan-ip>:8000` | Development computer's LAN address |

For a physical device, use the same network as the computer and allow local access if iOS prompts. Android cleartext HTTP and iOS local-network ATS settings apply to debug builds. `API_BASE_URL` is the only backend setting and supplies the base address for both API requests and relative illustration URLs.

## Architecture and project structure

```text
lib/
  app/                         Material app and GetIt composition
  core/                        API configuration, Dio, retries, typed failures
  features/dashboard/
    data/                      Retrofit, checked DTOs, repository mapping
    domain/                    Entities, use cases, route solver
    presentation/              Cubit, dashboard, autocomplete, route map
  l10n/                        English and German ARB files and delegates
  shared/                      Theme, images, status views
test/                          Unit, Cubit, widget tests and fixtures
integration_test/              Device-level journey flow
android/  ios/  web/            Platform configuration and launcher assets
```

The data layer uses Retrofit to call `/connections` and `/cities`, validates JSON, and maps DTOs to domain entities. The domain holds pure Dart entities and routing logic behind a repository contract. The presentation layer handles user input and renders Cubit state.

GetIt wires shared dependencies and creates DashboardCubit instances on demand. BlocProvider creates the dashboard's Cubit, starts its first load, and closes it. Equatable gives state and domain entities value equality.

## Cheapest-route algorithm

`ShortestPathSolver` builds adjacency lists for directed flights and records the lowest known price to each city. It scans for the cheapest unvisited city, marks it visited, and updates cheaper prices through its outgoing flights. Once the destination is reached, it follows predecessor flights back to the departure and reverses them into journey order. Cities tied on price are visited in name order. Equal-price parallel flights keep the first edge in API order.

Time is **O(V² + E)** and space is **O(V + E)** for V cities and E flights. Flutter's `compute` runs the calculation in a background isolate on native platforms and on the current event loop on web.

## Key technical decisions

- Flight data determines which cities are selectable. Optional illustrations load after the dashboard is usable, and refresh completes when the flight request finishes. If a newer load starts, older illustration results are ignored.
- Data and journey search have independent statuses. A failed refresh keeps usable flights and an existing journey. Changing a selection or refreshing invalidates an older search result. A route retry uses the loaded flights. State updates use named values and explicit flags to clear selections, journeys, or failures.
- Dio checks the top-level JSON type before Retrofit casts it. Checked DTOs validate coordinates during deserialization, and the repository maps valid DTOs to domain entities. Automatic retries are limited to two for GET connection or receive timeouts and respect cancellation. Manual retry availability depends on the typed failure.
- The API defines fares as raw integers with unspecified currency and minor units. The app formats those integers for the current locale.
- The map draws one line per flight, unwraps longitudes for camera fitting across the antimeridian, and keeps attribution clickable. Tile requests use the built-in cache, a stable native user agent, and the visible viewport. [OpenStreetMap tile usage policy](https://operations.osmfoundation.org/policies/tiles/)

## Generate and test

```sh
flutter pub get
dart run build_runner build
flutter gen-l10n
dart format lib test integration_test
flutter analyze
flutter test
flutter test --coverage
flutter test --dart-define=VERIFY_SUPPLIED_API=true
flutter test integration_test -d <device-id>
flutter build apk --debug
flutter build web
flutter build ios --debug --no-codesign
```

The standard suite uses deterministic fixtures. Tests under `test/core/network` cover retry and cancellation. Dashboard tests are grouped by data, domain, Cubit, page, and widget responsibilities. The suite includes route geometry and German layouts at 2× text scaling. The device test covers autocomplete through to the connecting itinerary and fullscreen map. Automated UI tests disable external map tiles.

The opt-in test under `test/api` requires the running backend and checks routes and decodes all seven supplied illustrations. HTTP regressions cover cancellation, bounded retry, and a non-JSON 503 that previously lost its status during decoding.

## Validation results

| Check | Result |
| --- | --- |
| SDK | Flutter 3.50.1 stable, Dart 3.14.0 |
| Static analysis | No issues |
| Standard suite and coverage run | 87 passed, 1 opt-in API test skipped |
| Line coverage | 94.41% overall (929/984), 96.88% handwritten (744/768) |
| Live API suite | 88 passed |
| Android integration | 1 passed on Android 16 x64 (`emulator-5556`) |
| Android debug APK and web | Both built successfully |
| iOS | Prior Xcode asset-agent blocker carries forward |

The supplied API returned nine flight connections and seven illustrated destinations. The live suite verified London → Porto (50), London → Tokyo → Sydney (320), and unreachable Porto → London.

## Known limitations

- This host's Xcode could not launch `AssetCatalogSimulatorAgent` for either the unsigned build or the iOS simulator test. A fresh Flutter template reproduced the CoreSimulator handshake failure. Physical-device deployment remains unverified.
- Flutter 3.50 deprecates the bundled Material import and the Material and Cupertino delegates referenced by Flutter-generated localization code. Flutter recommends the standalone design packages. The existing bundled Material UI uses import-level suppressions plus a localization-generator header for the generated delegates. [Flutter 3.50 release notes](https://flutter.dev/blog/whats-new-in-flutter-3-50#decoupled-design-packages)
- The public map server requires connectivity, and Web Mercator clips polar latitudes.

## Future improvements

Cache previously fetched flight data for offline access, improve destination discovery and map interactions, and extend accessibility checks across devices. Production distribution would use HTTPS, approved application identifiers, release signing, a tile provider sized for the expected traffic, and remote crash monitoring.
