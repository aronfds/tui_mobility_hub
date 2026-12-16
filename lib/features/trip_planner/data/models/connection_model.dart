import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/flight_connection.dart';
import 'coordinate_model.dart';

class ConnectionModel {
  const ConnectionModel({
    required this.from,
    required this.to,
    required this.price,
    required this.fromCoordinate,
    required this.toCoordinate,
  });

  final String from;
  final String to;
  final double price;
  final CoordinateModel fromCoordinate;
  final CoordinateModel toCoordinate;

  factory ConnectionModel.fromJson(Map<String, dynamic> json) {
    final from = json['from'];
    final to = json['to'];
    final price = json['price'];
    final coordinates = json['coordinates'];
    if (from is! String ||
        from.trim().isEmpty ||
        to is! String ||
        to.trim().isEmpty) {
      throw const AppException(
        'A flight connection is missing a valid city name.',
      );
    }
    if (price is! num || !price.toDouble().isFinite) {
      throw const AppException('A flight connection has an invalid price.');
    }
    if (price.toDouble() < 0) {
      throw const AppException('The API contains a negative flight price.');
    }
    if (coordinates is! Map) {
      throw const AppException(
        'A flight connection is missing endpoint coordinates.',
      );
    }
    final fromJson = coordinates['from'];
    final toJson = coordinates['to'];
    if (fromJson is! Map || toJson is! Map) {
      throw const AppException(
        'A flight connection is missing endpoint coordinates.',
      );
    }
    return ConnectionModel(
      from: from.trim(),
      to: to.trim(),
      price: price.toDouble(),
      fromCoordinate: CoordinateModel.fromJson(
        Map<String, dynamic>.from(fromJson),
      ),
      toCoordinate: CoordinateModel.fromJson(Map<String, dynamic>.from(toJson)),
    );
  }

  FlightConnection toEntity() => FlightConnection(
    from: from,
    to: to,
    price: price,
    fromCoordinate: fromCoordinate.toEntity(),
    toCoordinate: toCoordinate.toEntity(),
  );
}
