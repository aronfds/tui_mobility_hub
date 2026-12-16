import 'coordinate.dart';

class FlightConnection {
  const FlightConnection({
    required this.from,
    required this.to,
    required this.price,
    required this.fromCoordinate,
    required this.toCoordinate,
  });

  final String from;
  final String to;
  final double price;
  final Coordinate fromCoordinate;
  final Coordinate toCoordinate;
}
