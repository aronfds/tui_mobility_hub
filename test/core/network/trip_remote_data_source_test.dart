import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tui_flutter_app/core/network/network_client.dart';
import 'package:tui_flutter_app/features/trip_planner/data/datasources/trip_remote_data_source.dart';

class MockNetworkClient extends Mock implements NetworkClient {}

void main() {
  test('remote data source uses the injected network client', () async {
    final networkClient = MockNetworkClient();
    final baseUrl = Uri.parse('http://127.0.0.1:8000');
    final connectionsUrl = baseUrl.resolve('/connections');
    final citiesUrl = baseUrl.resolve('/cities');

    when(() => networkClient.getJson(connectionsUrl)).thenAnswer(
      (_) async => {
        'connections': [
          {
            'from': 'A',
            'to': 'B',
            'price': 42,
            'coordinates': {
              'from': {'lat': 1, 'long': 2},
              'to': {'lat': 3, 'long': 4},
            },
          },
        ],
      },
    );
    when(() => networkClient.getJson(citiesUrl)).thenAnswer(
      (_) async => {
        'cities': [
          {'name': 'A', 'imageUrl': '/assets/cities/a.svg'},
        ],
      },
    );

    final dataSource = TripRemoteDataSourceImpl(networkClient, baseUrl);

    final connections = await dataSource.getConnections();
    final cities = await dataSource.getCities();

    expect(connections.single.from, 'A');
    expect(connections.single.price, 42);
    expect(cities.single.imageUrl, '/assets/cities/a.svg');
    verify(() => networkClient.getJson(connectionsUrl)).called(1);
    verify(() => networkClient.getJson(citiesUrl)).called(1);
  });
}
