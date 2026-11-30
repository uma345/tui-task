// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/journey.dart';
import 'package:tui_hub_mobility/l10n/generated/app_localizations.dart';

class JourneySummary extends StatelessWidget {
  const JourneySummary(this.journey, {super.key});

  final Journey journey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final price = l10n.price(journey.totalPrice);
    return Card(
      margin: EdgeInsets.zero,
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: colors.onPrimaryContainer),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.journey(journey.legs.first.from, journey.legs.last.to),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: colors.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 16,
                children: [
                  Text(l10n.flights(journey.legs.length)),
                  Text(l10n.stops(journey.stops)),
                ],
              ),
              const SizedBox(height: 12),
              Text(l10n.total),
              Text(
                price,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: colors.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
