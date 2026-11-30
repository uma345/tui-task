import 'package:tui_hub_mobility/features/dashboard/domain/entities/destination.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/repositories/dashboard_repository.dart';

class FetchDestinations {
  const FetchDestinations(this._repository);
  final DashboardRepository _repository;

  Future<List<Destination>> call() => _repository.fetchDestinations();
}
