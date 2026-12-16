import '../entities/city.dart';
import '../entities/flight_connection.dart';

abstract class TripRepository {
  Future<List<City>> getCities();
  Future<List<FlightConnection>> getConnections();
}
