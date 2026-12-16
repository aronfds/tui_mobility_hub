import '../entities/flight_connection.dart';
import '../repositories/trip_repository.dart';

import 'package:injectable/injectable.dart';

@lazySingleton
class GetConnections {
  const GetConnections(this.repository);

  final TripRepository repository;

  Future<List<FlightConnection>> call() => repository.getConnections();
}
