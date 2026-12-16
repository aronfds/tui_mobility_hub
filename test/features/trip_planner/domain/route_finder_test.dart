import 'package:flutter_test/flutter_test.dart';
import 'package:tui_flutter_app/core/errors/app_exception.dart';
import 'package:tui_flutter_app/features/trip_planner/domain/entities/coordinate.dart';
import 'package:tui_flutter_app/features/trip_planner/domain/entities/flight_connection.dart';
import 'package:tui_flutter_app/features/trip_planner/domain/usecases/find_cheapest_route.dart';

void main() {
  const finder = FindCheapestRoute();

  FlightConnection leg(
    String from,
    String to,
    double price, {
    double fromLat = 0,
    double fromLong = 0,
  }) {
    return FlightConnection(
      from: from,
      to: to,
      price: price,
      fromCoordinate: Coordinate(latitude: fromLat, longitude: fromLong),
      toCoordinate: Coordinate(latitude: fromLat + 1, longitude: fromLong + 1),
    );
  }

  test('finds a direct route', () {
    final result = finder
        .findAll(
          connections: [leg('London', 'Tokyo', 220)],
          departure: 'London',
          destination: 'Tokyo',
        )
        .single;
    expect(result.legs.map((item) => item.to), ['Tokyo']);
    expect(result.totalPrice, 220);
  });

  test('finds and reconstructs the cheapest indirect route', () {
    final result = finder
        .findAll(
          connections: [
            leg('London', 'Tokyo', 220),
            leg('London', 'New York', 400),
            leg('New York', 'Los Angeles', 120),
            leg('Los Angeles', 'Tokyo', 150),
          ],
          departure: 'London',
          destination: 'Tokyo',
        )
        .first;
    expect(result.legs.map((item) => item.from).toList(), ['London']);
    expect(result.legs.map((item) => item.to).toList(), ['Tokyo']);
    expect(result.totalPrice, 220);
  });

  test('chooses an indirect route over a more expensive direct route', () {
    final result = finder
        .findAll(
          connections: [
            leg('A', 'B', 500),
            leg('A', 'C', 100),
            leg('C', 'B', 100),
          ],
          departure: 'A',
          destination: 'B',
        )
        .first;
    expect(result.legs.map((item) => item.to).toList(), ['C', 'B']);
    expect(result.totalPrice, 200);
  });

  test('returns every simple route ordered from lowest to highest fare', () {
    final routes = finder.findAll(
      connections: [
        leg('A', 'B', 6),
        leg('A', 'C', 1),
        leg('C', 'B', 1),
        leg('A', 'D', 2),
        leg('D', 'B', 3),
        leg('B', 'A', 1),
      ],
      departure: 'A',
      destination: 'B',
    );

    expect(routes, hasLength(3));
    expect(routes.map((route) => route.totalPrice), [2, 5, 6]);
    expect(routes.map((route) => route.legs.map((leg) => leg.to).toList()), [
      ['C', 'B'],
      ['D', 'B'],
      ['B'],
    ]);
  });

  test('returns only the five cheapest routes', () {
    final connections = <FlightConnection>[];
    for (var index = 0; index < 6; index++) {
      final middleCity = 'M$index';
      connections
        ..add(leg('A', middleCity, index + 1))
        ..add(leg(middleCity, 'B', 1));
    }

    final routes = finder.findAll(
      connections: connections,
      departure: 'A',
      destination: 'B',
    );

    expect(routes, hasLength(5));
    expect(routes.map((route) => route.totalPrice), [2, 3, 4, 5, 6]);
  });

  test('returns no route for disconnected cities', () {
    final routes = finder.findAll(
      connections: [leg('A', 'B', 100)],
      departure: 'B',
      destination: 'A',
    );
    expect(routes, isEmpty);
  });

  test('returns no routes when departure and destination are the same', () {
    final routes = finder.findAll(
      connections: [leg('A', 'B', 100)],
      departure: 'A',
      destination: 'A',
    );
    expect(routes, isEmpty);
  });

  test('handles cycles and duplicate connections', () {
    final result = finder
        .findAll(
          connections: [
            leg('A', 'B', 80),
            leg('A', 'B', 50),
            leg('B', 'A', 20),
            leg('B', 'C', 30),
          ],
          departure: 'A',
          destination: 'C',
        )
        .first;
    expect(result.legs.map((item) => item.to).toList(), ['B', 'C']);
    expect(result.totalPrice, 80);
  });

  test('allows zero-price edges', () {
    final result = finder
        .findAll(
          connections: [leg('A', 'B', 0)],
          departure: 'A',
          destination: 'B',
        )
        .single;
    expect(result.totalPrice, 0);
  });

  test('rejects negative prices', () {
    expect(
      () => finder.findAll(
        connections: [leg('A', 'B', -1)],
        departure: 'A',
        destination: 'B',
      ),
      throwsA(isA<AppException>()),
    );
  });

  test('rejects unknown cities', () {
    expect(
      () => finder.findAll(
        connections: [leg('A', 'B', 100)],
        departure: 'Unknown',
        destination: 'B',
      ),
      throwsA(isA<AppException>()),
    );
  });
}
