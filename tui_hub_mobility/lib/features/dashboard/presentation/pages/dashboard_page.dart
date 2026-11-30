// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tui_hub_mobility/core/errors/failure.dart';
import 'package:tui_hub_mobility/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:tui_hub_mobility/features/dashboard/presentation/cubit/dashboard_state.dart';
import 'package:tui_hub_mobility/features/dashboard/presentation/pages/journey_map_page.dart';
import 'package:tui_hub_mobility/features/dashboard/presentation/widgets/destination_carousel.dart';
import 'package:tui_hub_mobility/features/dashboard/presentation/widgets/flight_timeline.dart';
import 'package:tui_hub_mobility/features/dashboard/presentation/widgets/journey_map.dart';
import 'package:tui_hub_mobility/features/dashboard/presentation/widgets/journey_search_form.dart';
import 'package:tui_hub_mobility/features/dashboard/presentation/widgets/journey_summary.dart';
import 'package:tui_hub_mobility/l10n/generated/app_localizations.dart';
import 'package:tui_hub_mobility/shared/widgets/status_view.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({required this.showTiles, super.key});

  final bool showTiles;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final cubit = context.read<DashboardCubit>();

    return Scaffold(
      appBar: AppBar(
        toolbarHeight:
            56 + (MediaQuery.textScalerOf(context).scale(22) - 22) * 2.5,
        title: Text(
          l10n.title,
          maxLines: 2,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          BlocSelector<DashboardCubit, DashboardState, bool>(
            selector: (state) =>
                state.status == DashboardStatus.loading || state.refreshing,
            builder: (_, busy) => IconButton(
              tooltip: l10n.refresh,
              onPressed: busy ? null : cubit.load,
              icon: const Icon(Icons.refresh),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: cubit.load,
          semanticsLabel: l10n.refreshing,
          child: LayoutBuilder(
            builder: (context, size) => SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.symmetric(
                horizontal: size.maxWidth >= 650 ? 28 : 16,
              ).copyWith(top: 12, bottom: 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 940),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              colors.primaryContainer,
                              colors.secondaryContainer,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.travel_explore,
                                color: colors.onPrimaryContainer,
                                size: 32,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                l10n.headline,
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  color: colors.onPrimaryContainer,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                l10n.intro,
                                style: TextStyle(
                                  color: colors.onPrimaryContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      _DataStatus(showTiles: showTiles),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DataStatus extends StatelessWidget {
  const _DataStatus({required this.showTiles});

  final bool showTiles;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<DashboardCubit>();
    return BlocBuilder<DashboardCubit, DashboardState>(
      buildWhen: (a, b) =>
          a.status != b.status ||
          a.failure != b.failure ||
          a.refreshing != b.refreshing,
      builder: (context, state) {
        final failure = state.failure;
        final error = failure == null
            ? null
            : StatusView(
                message: _failureMessage(l10n, failure.kind),
                icon: Icons.cloud_off_outlined,
                action: failure.canRetry
                    ? TextButton(
                        onPressed: cubit.load,
                        child: Text(l10n.retryLoad),
                      )
                    : null,
              );
        return switch (state.status) {
          DashboardStatus.initial ||
          DashboardStatus.loading => StatusView(message: l10n.load),
          DashboardStatus.empty => StatusView(
            message: l10n.empty,
            icon: Icons.flight_outlined,
          ),
          DashboardStatus.error => error!,
          DashboardStatus.ready => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.refreshing)
                LinearProgressIndicator(semanticsLabel: l10n.refreshing),
              if (error != null) ...[error, const SizedBox(height: 12)],
              const JourneySearchForm(),
              _JourneyResults(showTiles: showTiles),
              const SizedBox(height: 22),
              const DestinationCarousel(),
            ],
          ),
        };
      },
    );
  }
}

class _JourneyResults extends StatelessWidget {
  const _JourneyResults({required this.showTiles});

  final bool showTiles;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<DashboardCubit, DashboardState>(
      buildWhen: (a, b) =>
          a.journeyStatus != b.journeyStatus || a.journey != b.journey,
      builder: (context, state) {
        final journey = state.journey;
        final child = switch (state.journeyStatus) {
          JourneyStatus.idle => const SizedBox.shrink(),
          JourneyStatus.searching => StatusView(message: l10n.searching),
          JourneyStatus.noRoute => StatusView(
            message: l10n.noRoute(state.departure!, state.destination!),
            icon: Icons.alt_route,
          ),
          JourneyStatus.error => StatusView(
            message: l10n.routeFailed,
            icon: Icons.warning_amber,
            action: TextButton(
              onPressed: context.read<DashboardCubit>().search,
              child: Text(l10n.retrySearch),
            ),
          ),
          JourneyStatus.found => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              JourneySummary(journey!),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(l10n.map, style: Theme.of(context).textTheme.titleLarge),
                  IconButton(
                    tooltip: l10n.openMap,
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) =>
                            JourneyMapPage(journey, showTiles: showTiles),
                      ),
                    ),
                    icon: const Icon(Icons.fullscreen),
                  ),
                ],
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  height: 300 + MediaQuery.textScalerOf(context).scale(18),
                  child: JourneyMap(journey, showTiles: showTiles),
                ),
              ),
              const SizedBox(height: 8),
              FlightTimeline(journey),
            ],
          ),
        };
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: state.journeyStatus == JourneyStatus.idle
              ? child
              : Padding(
                  key: ValueKey(state.journeyStatus),
                  padding: const EdgeInsets.only(top: 16),
                  child: child,
                ),
        );
      },
    );
  }
}

String _failureMessage(AppLocalizations l10n, FailureKind failure) =>
    switch (failure) {
      FailureKind.network => l10n.network,
      FailureKind.timeout => l10n.timeout,
      FailureKind.unauthorized => l10n.unauthorized,
      FailureKind.server => l10n.server,
      FailureKind.request || FailureKind.cancelled => l10n.requestFailed,
      FailureKind.malformed => l10n.malformed,
    };
