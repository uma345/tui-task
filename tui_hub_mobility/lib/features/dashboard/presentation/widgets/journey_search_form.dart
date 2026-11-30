// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tui_hub_mobility/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:tui_hub_mobility/features/dashboard/presentation/cubit/dashboard_state.dart';
import 'package:tui_hub_mobility/features/dashboard/presentation/widgets/city_autocomplete_field.dart';
import 'package:tui_hub_mobility/l10n/generated/app_localizations.dart';

class JourneySearchForm extends StatelessWidget {
  const JourneySearchForm({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return BlocBuilder<DashboardCubit, DashboardState>(
      buildWhen: (before, after) =>
          before.destinations != after.destinations ||
          before.departure != after.departure ||
          before.destination != after.destination ||
          before.canSearch != after.canSearch,
      builder: (context, state) {
        final cubit = context.read<DashboardCubit>();
        final cities = [for (final item in state.destinations) item.name];
        final departure = CityAutocompleteField(
          cities: cities,
          selected: state.departure,
          label: l10n.departure,
          icon: Icons.flight_takeoff,
          onSelected: cubit.selectDeparture,
        );
        final destination = CityAutocompleteField(
          cities: cities,
          selected: state.destination,
          label: l10n.destination,
          icon: Icons.flight_land,
          onSelected: cubit.selectDestination,
        );
        final swap = IconButton.outlined(
          onPressed: state.departure == null && state.destination == null
              ? null
              : () {
                  FocusScope.of(context).unfocus();
                  cubit.swap();
                },
          tooltip: l10n.swap,
          icon: const Icon(Icons.swap_horiz),
        );

        return Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.plan, style: theme.textTheme.titleLarge),
                const SizedBox(height: 18),
                LayoutBuilder(
                  builder: (_, constraints) => constraints.maxWidth >= 540
                      ? Row(
                          children: [
                            Expanded(child: departure),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: swap,
                            ),
                            Expanded(child: destination),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            departure,
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: swap,
                            ),
                            destination,
                          ],
                        ),
                ),
                if (state.departure != null &&
                    state.departure == state.destination)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      l10n.sameCity,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: state.canSearch
                      ? () {
                          FocusScope.of(context).unfocus();
                          cubit.search();
                        }
                      : null,
                  icon: const Icon(Icons.search),
                  label: Text(l10n.search, textAlign: TextAlign.center),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
