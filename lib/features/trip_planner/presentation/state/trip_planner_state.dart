import '../../domain/entities/city.dart';
import '../../domain/entities/coordinate.dart';
import '../../domain/entities/flight_connection.dart';
import '../../domain/entities/route_result.dart';

enum TripPlannerStatus { initial, loading, success, empty, error }

class TripPlannerState {
  const TripPlannerState({
    this.status = TripPlannerStatus.initial,
    this.cities = const [],
    this.connections = const [],
    this.departure,
    this.destination,
    this.route,
    this.routes = const [],
    this.selectedRouteIndex,
    this.routeCoordinates = const [],
    this.routeCities = const [],
    this.noRoute = false,
    this.message,
  });

  final TripPlannerStatus status;
  final List<City> cities;
  final List<FlightConnection> connections;
  final String? departure;
  final String? destination;
  final RouteResult? route;
  final List<RouteResult> routes;
  final int? selectedRouteIndex;
  final List<Coordinate> routeCoordinates;
  final List<String> routeCities;
  final bool noRoute;
  final String? message;

  TripPlannerState copyWith({
    TripPlannerStatus? status,
    List<City>? cities,
    List<FlightConnection>? connections,
    String? departure,
    String? destination,
    RouteResult? route,
    List<RouteResult>? routes,
    int? selectedRouteIndex,
    List<Coordinate>? routeCoordinates,
    List<String>? routeCities,
    bool? noRoute,
    String? message,
  }) {
    return TripPlannerState(
      status: status ?? this.status,
      cities: cities ?? this.cities,
      connections: connections ?? this.connections,
      departure: departure ?? this.departure,
      destination: destination ?? this.destination,
      route: route,
      routes: routes ?? this.routes,
      selectedRouteIndex: selectedRouteIndex,
      routeCoordinates: routeCoordinates ?? this.routeCoordinates,
      routeCities: routeCities ?? this.routeCities,
      noRoute: noRoute ?? this.noRoute,
      message: message,
    );
  }
}
