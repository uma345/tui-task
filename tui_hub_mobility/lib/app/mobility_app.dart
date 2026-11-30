// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tui_hub_mobility/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:tui_hub_mobility/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:tui_hub_mobility/l10n/generated/app_localizations.dart';
import 'package:tui_hub_mobility/shared/theme/app_theme.dart';

class MobilityApp extends StatelessWidget {
  const MobilityApp({
    required this.createDashboard,
    this.showTiles = true,
    super.key,
  });

  final DashboardCubit Function() createDashboard;
  final bool showTiles;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    onGenerateTitle: (context) => AppLocalizations.of(context)!.title,
    theme: appTheme(Brightness.light),
    darkTheme: appTheme(Brightness.dark),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: BlocProvider(
      create: (_) => createDashboard()..load(),
      child: DashboardPage(showTiles: showTiles),
    ),
  );
}
