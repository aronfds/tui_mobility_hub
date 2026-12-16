import '../../domain/entities/city.dart';
import '../../../../core/errors/app_exception.dart';

class CityModel {
  const CityModel({
    required this.name,
    required this.imageUrl,
    required this.baseUrl,
  });

  final String name;
  final String imageUrl;
  final Uri baseUrl;

  factory CityModel.fromJson(Map<String, dynamic> json, Uri baseUrl) {
    final name = json['name'];
    final imageUrl = json['imageUrl'];
    if (name is! String || name.trim().isEmpty) {
      throw const AppException('A city record is missing a valid name.');
    }
    if (imageUrl is! String || imageUrl.trim().isEmpty) {
      throw const AppException('A city record is missing an image URL.');
    }
    return CityModel(
      name: name.trim(),
      imageUrl: imageUrl.trim(),
      baseUrl: baseUrl,
    );
  }

  City toEntity() {
    final rawUri = Uri.parse(imageUrl);
    final resolvedUrl = rawUri.hasScheme
        ? rawUri
        : baseUrl.resolve(rawUri.path);
    return City(name: name, imageUrl: resolvedUrl);
  }
}
