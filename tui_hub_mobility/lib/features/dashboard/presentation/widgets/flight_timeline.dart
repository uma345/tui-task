// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/journey.dart';
import 'package:tui_hub_mobility/l10n/generated/app_localizations.dart';

class FlightTimeline extends StatelessWidget {
  const FlightTimeline(this.journey, {super.key});

  final Journey journey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.itinerary, style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (index, leg) in journey.legs.indexed) ...[
                if (index > 0)
                  const Divider(height: 1, indent: 52, endIndent: 16),
                ListTile(
                  leading: Icon(Icons.flight, color: theme.colorScheme.primary),
                  title: Text(l10n.journey(leg.from, leg.to)),
                  subtitle: Text(l10n.legPrice(l10n.price(leg.price))),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
