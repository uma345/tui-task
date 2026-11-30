import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:tui_hub_mobility/app/injection_container.dart';
import 'package:tui_hub_mobility/app/mobility_app.dart';
import 'package:tui_hub_mobility/features/dashboard/presentation/cubit/dashboard_cubit.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = FlutterError.presentError;
  PlatformDispatcher.instance.onError = (error, stack) {
    developer.log(
      'Unhandled application error',
      error: error,
      stackTrace: stack,
    );
    return false;
  };

  final services = GetIt.instance;
  registerDependencies(services);
  runApp(MobilityApp(createDashboard: services.get<DashboardCubit>));
}
