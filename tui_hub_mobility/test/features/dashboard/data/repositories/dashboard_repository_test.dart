import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tui_hub_mobility/core/errors/failure.dart';
import 'package:tui_hub_mobility/core/network/dio_client.dart';
import 'package:tui_hub_mobility/features/dashboard/data/api/dashboard_api.dart';
import 'package:tui_hub_mobility/features/dashboard/data/datasources/dashboard_remote_data_source.dart';
import 'package:tui_hub_mobility/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/destination.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/flight_leg.dart';
import 'package:tui_hub_mobility/features/dashboard/domain/entities/geo_coordinate.dart';

import '../../../../fixtures/connection_json.dart';
import '../../../../fixtures/http_fixture.dart';

void main() {
  final base = Uri.parse('http://localhost:8000');
  late Dio dio;
  late DashboardRepositoryImpl repository;

  setUp(() {
    dio = createDio(base);
    repository = DashboardRepositoryImpl(
      DashboardRemoteDataSource(DashboardApi(dio)),
      base,
    );
  });
  tearDown(() => dio.close(force: true));

  test(
    'Retrofit maps connections and resolves optional destination images',
    () async {
      dio.httpClientAdapter = StubHttpAdapter(
        (request) => request.path == '/connections'
            ? jsonResponse({
                'connections': [connectionJson()],
              })
            : jsonResponse({
                'cities': [
                  {'name': 'Alder', 'imageUrl': '/assets/city.svg'},
                  {'name': 'Dune', 'imageUrl': 'https://example.com/city.jpg'},
                  {'name': 'Elm'},
                ],
              }),
      );
      expect(
        (await repository.fetchConnections()).single,
        const FlightLeg(
          from: 'Alder',
          to: 'Bay',
          price: 22,
          origin: GeoCoordinate(5, 178),
          destination: GeoCoordinate(-12.5, -176.5),
        ),
      );
      final destinations = await repository.fetchDestinations();
      expect(destinations, [
        Destination('Alder', image: base.resolve('/assets/city.svg')),
        Destination('Dune', image: Uri.parse('https://example.com/city.jpg')),
        const Destination('Elm'),
      ]);
    },
  );

  for (final payload in <Object?>[null, [], true, 'connections']) {
    test(
      'rejects top-level ${jsonEncode(payload)} before generated cast',
      () async {
        var attempts = 0;
        dio.httpClientAdapter = StubHttpAdapter((_) {
          attempts++;
          return jsonResponse(payload);
        });
        await expectLater(
          repository.fetchConnections(),
          throwsA(const Failure(FailureKind.malformed, statusCode: 200)),
        );
        expect(attempts, 1);
      },
    );
  }

  for (final connections in <Object?>[
    null,
    12,
    <String, dynamic>{},
    [false],
  ]) {
    test('rejects a malformed connections envelope ($connections)', () async {
      dio.httpClientAdapter = StubHttpAdapter(
        (_) => jsonResponse({'connections': connections}),
      );
      await expectLater(
        repository.fetchConnections(),
        throwsA(const Failure(FailureKind.malformed)),
      );
    });
  }

  test('maps invalid JSON and invalid connection fields', () async {
    dio.httpClientAdapter = StubHttpAdapter(
      (_) => ResponseBody.fromString(
        '{broken',
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      ),
    );
    await expectLater(
      repository.fetchConnections(),
      throwsA(
        isA<Failure>().having(
          (error) => error.kind,
          'kind',
          FailureKind.malformed,
        ),
      ),
    );
    dio.httpClientAdapter = StubHttpAdapter(
      (_) => jsonResponse({
        'connections': [
          {'from': 'Alder'},
        ],
      }),
    );
    await expectLater(
      repository.fetchConnections(),
      throwsA(const Failure(FailureKind.malformed)),
    );
  });

  for (final (status, kind) in [
    (401, FailureKind.unauthorized),
    (403, FailureKind.unauthorized),
    (404, FailureKind.request),
    (503, FailureKind.server),
  ]) {
    test('preserves HTTP $status without retrying', () async {
      var attempts = 0;
      dio.httpClientAdapter = StubHttpAdapter((_) {
        attempts++;
        return jsonResponse({'error': 'failed'}, status: status);
      });
      await expectLater(
        repository.fetchConnections(),
        throwsA(Failure(kind, statusCode: status)),
      );
      expect(attempts, 1);
    });
  }

  test(
    'preserves HTTP status when an error body contains invalid JSON',
    () async {
      dio.httpClientAdapter = StubHttpAdapter(
        (_) => ResponseBody.fromString(
          'proxy maintenance',
          503,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
      );
      await expectLater(
        repository.fetchConnections(),
        throwsA(const Failure(FailureKind.server, statusCode: 503)),
      );
    },
  );

  test('keeps unexpected programming errors visible', () async {
    dio.httpClientAdapter = StubHttpAdapter(
      (_) => throw StateError('Adapter bug'),
    );
    await expectLater(
      repository.fetchConnections(),
      throwsA(
        isA<DioException>().having(
          (error) => error.error,
          'cause',
          isA<StateError>(),
        ),
      ),
    );
  });

  for (final (type, kind) in [
    (DioExceptionType.connectionError, FailureKind.network),
    (DioExceptionType.sendTimeout, FailureKind.timeout),
    (DioExceptionType.cancel, FailureKind.cancelled),
  ]) {
    test('maps ${type.name} without retry', () async {
      var requests = 0;
      dio.httpClientAdapter = StubHttpAdapter((request) {
        requests++;
        throw DioException(requestOptions: request, type: type);
      });
      await expectLater(repository.fetchConnections(), throwsA(Failure(kind)));
      expect(requests, 1);
    });
  }
}
