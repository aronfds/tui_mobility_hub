import '../../domain/entities/city.dart';
import '../../domain/entities/flight_connection.dart';
import '../../domain/repositories/trip_repository.dart';
import '../datasources/trip_remote_data_source.dart';

import 'package:injectable/injectable.dart';

@LazySingleton(as: TripRepository)
class TripRepositoryImpl implements TripRepository {
  const TripRepositoryImpl(this.remoteDataSource);

  final TripRemoteDataSource remoteDataSource;

  @override
  Future<List<City>> getCities() async {
    final models = await remoteDataSource.getCities();
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<List<FlightConnection>> getConnections() async {
    final models = await remoteDataSource.getConnections();
    return models.map((model) => model.toEntity()).toList(growable: false);
  }
}
