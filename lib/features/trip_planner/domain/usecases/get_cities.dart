import '../entities/city.dart';
import '../repositories/trip_repository.dart';

import 'package:injectable/injectable.dart';

@lazySingleton
class GetCities {
  const GetCities(this.repository);

  final TripRepository repository;

  Future<List<City>> call() => repository.getCities();
}
