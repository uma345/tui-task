import 'dart:ui' show PointerDeviceKind;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/destination.dart';
import 'package:tui_hub_mobility/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:tui_hub_mobility/features/dashboard/presentation/cubit/dashboard_state.dart';
import 'package:tui_hub_mobility/l10n/generated/app_localizations.dart';
import 'package:tui_hub_mobility/shared/widgets/destination_image.dart';

class DestinationCarousel extends StatelessWidget {
  const DestinationCarousel({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<DashboardCubit, DashboardState>(
      buildWhen: (before, after) =>
          before.destinations != after.destinations ||
          before.destination != after.destination,
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.explore, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (_, constraints) {
              final width = constraints.maxWidth;
              final fraction = width >= 760
                  ? .34
                  : width >= 520
                  ? .49
                  : .80;
              return _DestinationPages(
                key: ValueKey(fraction),
                fraction: fraction,
                destinations: state.destinations,
                selected: state.destination,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DestinationPages extends StatefulWidget {
  const _DestinationPages({
    required this.fraction,
    required this.destinations,
    required this.selected,
    super.key,
  });

  final double fraction;
  final List<Destination> destinations;
  final String? selected;

  @override
  State<_DestinationPages> createState() => _DestinationPagesState();
}

class _DestinationPagesState extends State<_DestinationPages> {
  late final _controller = PageController(viewportFraction: widget.fraction);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final labelHeight = MediaQuery.textScalerOf(context).scale(18) * 2.8;
    return SizedBox(
      height: 141 + labelHeight,
      child: PageView.builder(
        scrollBehavior: ScrollConfiguration.of(context).copyWith(
          dragDevices: {
            ...ScrollConfiguration.of(context).dragDevices,
            PointerDeviceKind.mouse,
          },
        ),
        padEnds: false,
        controller: _controller,
        itemCount: widget.destinations.length,
        itemBuilder: (context, index) {
          final destination = widget.destinations[index];
          return Padding(
            padding: const EdgeInsetsDirectional.only(end: 10),
            child: _DestinationCard(
              destination: destination,
              selected: widget.selected == destination.name,
              onTap: () {
                FocusScope.of(context).unfocus();
                context.read<DashboardCubit>().selectDestination(
                  destination.name,
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _DestinationCard extends StatelessWidget {
  const _DestinationCard({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final Destination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      selected: selected,
      button: true,
      onTap: onTap,
      label: l10n.chooseCity(destination.name),
      child: Card(
        margin: EdgeInsets.zero,
        color: selected ? colors.primaryContainer : colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? colors.primary : colors.outlineVariant,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 132,
                  child: DestinationImage(destination.image),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            destination.name,
                            style: theme.textTheme.titleMedium,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (selected)
                          Icon(Icons.check_circle, color: colors.primary),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
