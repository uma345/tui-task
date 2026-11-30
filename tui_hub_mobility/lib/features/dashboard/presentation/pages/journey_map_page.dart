// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/journey.dart';
import 'package:tui_hub_mobility/features/dashboard/presentation/widgets/journey_map.dart';
import 'package:tui_hub_mobility/l10n/generated/app_localizations.dart';

class JourneyMapPage extends StatelessWidget {
  const JourneyMapPage(this.journey, {required this.showTiles, super.key});

  final Journey journey;
  final bool showTiles;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.map)),
      body: SafeArea(
        top: false,
        child: JourneyMap(journey, showTiles: showTiles),
      ),
    );
  }
}
