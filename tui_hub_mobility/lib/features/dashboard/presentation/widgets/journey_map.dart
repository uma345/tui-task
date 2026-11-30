// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/geo_coordinate.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/journey.dart';
import 'package:tui_hub_mobility/l10n/generated/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

const _tiles = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
const _tileUserAgent = 'dev.mobility.tui_hub_mobility';

LatLng _point(GeoCoordinate coordinate) =>
    LatLng(coordinate.latitude, coordinate.longitude);

// The polyline layer wraps individual legs, but camera fitting uses literal
// longitudes. Unwrap consecutive endpoints into the same view before fitting.
List<LatLng> routeFitPoints(Iterable<LatLng> points) {
  final fitted = <LatLng>[];
  double? previousLongitude;
  var worldOffset = 0.0;
  for (final point in points) {
    if (previousLongitude != null) {
      final delta = point.longitude - previousLongitude;
      if (delta > 180) worldOffset -= 360;
      if (delta < -180) worldOffset += 360;
    }
    fitted.add(LatLng(point.latitude, point.longitude + worldOffset));
    previousLongitude = point.longitude;
  }
  return fitted;
}

class JourneyMap extends StatelessWidget {
  const JourneyMap(this.journey, {this.showTiles = true, super.key});

  final Journey journey;
  final bool showTiles;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final flights = journey.legs;
    final lines = [
      for (final leg in flights) [_point(leg.origin), _point(leg.destination)],
    ];
    final points = routeFitPoints(lines.expand((line) => line));
    final markers = [
      _marker(
        lines.first.first,
        Icons.flight_takeoff,
        l10n.mapDeparture(flights.first.from),
        colors.primaryContainer,
        colors.onPrimaryContainer,
      ),
      for (var index = 0; index < flights.length - 1; index++)
        _marker(
          lines[index].last,
          Icons.circle,
          l10n.mapStop(flights[index].to),
          colors.tertiaryContainer,
          colors.onTertiaryContainer,
        ),
      _marker(
        lines.last.last,
        Icons.location_on,
        l10n.mapArrival(flights.last.to),
        colors.primaryContainer,
        colors.onPrimaryContainer,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Semantics(
            label: l10n.map,
            child: FlutterMap(
              key: ValueKey(journey),
              options: MapOptions(
                initialCenter: lines.first.first,
                initialZoom: 2,
                initialCameraFit: CameraFit.coordinates(
                  coordinates: points,
                  padding: const EdgeInsets.all(32),
                  maxZoom: 10,
                ),
                maxZoom: 19,
                backgroundColor: colors.surfaceContainerHighest,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
              ),
              children: [
                if (showTiles)
                  TileLayer(
                    urlTemplate: _tiles,
                    userAgentPackageName: _tileUserAgent,
                    maxNativeZoom: 19,
                    panBuffer: 0,
                  ),
                PolylineLayer(
                  polylines: [
                    for (final line in lines)
                      Polyline(
                        points: line,
                        strokeWidth: 4,
                        color: colors.primary,
                        borderStrokeWidth: 2,
                        borderColor: colors.surface,
                      ),
                  ],
                ),
                MarkerLayer(markers: markers),
              ],
            ),
          ),
        ),
        TextButton(
          onPressed: () async {
            final opened = await launchUrl(
              Uri.https('www.openstreetmap.org', '/copyright'),
              mode: LaunchMode.externalApplication,
            );
            if (!opened && context.mounted) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(l10n.linkFailed)));
            }
          },
          child: Text(l10n.mapAttribution, textAlign: TextAlign.end),
        ),
      ],
    );
  }

  Marker _marker(
    LatLng point,
    IconData icon,
    String label,
    Color background,
    Color foreground,
  ) => Marker(
    point: point,
    width: 34,
    height: 34,
    child: Tooltip(
      message: label,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          shape: BoxShape.circle,
          border: Border.all(color: foreground),
        ),
        child: Icon(icon, size: 18, color: foreground),
      ),
    ),
  );
}
