import 'package:injectable/injectable.dart';

import '../../../../core/errors/app_exception.dart';
import '../entities/flight_connection.dart';
import '../entities/route_result.dart';

@lazySingleton
class FindCheapestRoute {
  const FindCheapestRoute();

  static const _maxRoutes = 5;

  List<RouteResult> findAll({
    required List<FlightConnection> connections,
    required String departure,
    required String destination,
  }) {
    if (departure.isEmpty || destination.isEmpty) {
      throw const AppException(
        'Please select both a departure and destination.',
      );
    }

    final knownCities = <String>{};
    final adjacency = <String, List<FlightConnection>>{};
    for (final connection in connections) {
      if (connection.price < 0) {
        throw const AppException('The API contains a negative flight price.');
      }
      knownCities
        ..add(connection.from)
        ..add(connection.to);
      adjacency.putIfAbsent(connection.from, () => []).add(connection);
    }

    if (!knownCities.contains(departure) ||
        !knownCities.contains(destination)) {
      throw const AppException(
        'The selected city is not present in the available connections.',
      );
    }
    if (departure == destination) {
      return const [];
    }

    final candidates = <_RankedRoute>[];
    final path = <FlightConnection>[];
    final visitedCities = <String>{departure};

    void visit(String currentCity) {
      if (currentCity == destination) {
        candidates.add(
          _RankedRoute(
            order: candidates.length,
            route: RouteResult(legs: List.of(path)),
          ),
        );
        return;
      }

      for (final connection in adjacency[currentCity] ?? const []) {
        if (!visitedCities.add(connection.to)) {
          continue;
        }
        path.add(connection);
        visit(connection.to);
        path.removeLast();
        visitedCities.remove(connection.to);
      }
    }

    visit(departure);
    candidates.sort((a, b) {
      final priceOrder = a.route.totalPrice.compareTo(b.route.totalPrice);
      return priceOrder != 0 ? priceOrder : a.order.compareTo(b.order);
    });
    return candidates
        .take(_maxRoutes)
        .map((candidate) => candidate.route)
        .toList(growable: false);
  }
}

class _RankedRoute {
  const _RankedRoute({required this.order, required this.route});

  final int order;
  final RouteResult route;
}
