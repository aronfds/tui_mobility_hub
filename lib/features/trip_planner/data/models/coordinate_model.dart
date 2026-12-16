import '../../domain/entities/coordinate.dart';
import '../../../../core/errors/app_exception.dart';

class CoordinateModel {
  const CoordinateModel({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  factory CoordinateModel.fromJson(Map<String, dynamic> json) {
    final latitude = json['lat'];
    final longitude = json['long'];
    if (latitude is! num || longitude is! num) {
      throw const AppException(
        'A connection contains invalid or missing coordinates.',
      );
    }
    final latitudeValue = latitude.toDouble();
    final longitudeValue = longitude.toDouble();
    if (!latitudeValue.isFinite ||
        !longitudeValue.isFinite ||
        latitudeValue < -90 ||
        latitudeValue > 90 ||
        longitudeValue < -180 ||
        longitudeValue > 180) {
      throw const AppException('A connection contains invalid coordinates.');
    }
    return CoordinateModel(latitude: latitudeValue, longitude: longitudeValue);
  }

  Coordinate toEntity() => Coordinate(latitude: latitude, longitude: longitude);
}
