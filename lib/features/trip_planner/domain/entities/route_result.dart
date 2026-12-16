import 'flight_connection.dart';

class RouteResult {
  RouteResult({required List<FlightConnection> legs})
    : legs = List.unmodifiable(legs);

  final List<FlightConnection> legs;

  double get totalPrice =>
      legs.fold<double>(0, (total, leg) => total + leg.price);
}
