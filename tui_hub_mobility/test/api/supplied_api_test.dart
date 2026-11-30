import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tui_hub_mobility/core/network/dio_client.dart';
import 'package:tui_hub_mobility/features/dashboard/data/api/dashboard_api.dart';
import 'package:tui_hub_mobility/features/dashboard/data/datasources/dashboard_remote_data_source.dart';
import 'package:tui_hub_mobility/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/services/shortest_path_solver.dart';

void main() {
  test(
    'supplied API supports direct, connecting, and unreachable journeys',
    () async {
      final base = Uri.parse('http://localhost:8000');
      final dio = createDio(base);
      addTearDown(() => dio.close(force: true));
      final repository = DashboardRepositoryImpl(
        DashboardRemoteDataSource(DashboardApi(dio)),
        base,
      );
      final connections = await repository.fetchConnections();
      final cities = await repository.fetchDestinations();
      const solver = ShortestPathSolver();
      expect(connections, hasLength(9));
      expect(cities, hasLength(7));
      expect(
        cities.every((city) => city.image?.path.endsWith('.svg') ?? false),
        isTrue,
      );
      for (final city in cities) {
        final picture = await vg.loadPicture(
          SvgNetworkLoader(city.image.toString()),
          null,
        );
        try {
          expect(picture.size.isEmpty, isFalse, reason: city.name);
        } finally {
          picture.picture.dispose();
        }
      }
      final direct = solver.solve(connections, 'London', 'Porto');
      expect(direct?.totalPrice, 50);
      expect(direct?.legs, hasLength(1));
      final connecting = solver.solve(connections, 'London', 'Sydney');
      expect(connecting?.totalPrice, 320);
      expect(connecting?.legs.map((leg) => leg.to), ['Tokyo', 'Sydney']);
      expect(solver.solve(connections, 'Porto', 'London'), isNull);
    },
    skip: !const bool.fromEnvironment('VERIFY_SUPPLIED_API'),
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
