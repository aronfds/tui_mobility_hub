import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/network_client.dart';
import '../../../../core/network/network_exception.dart';
import '../models/city_model.dart';
import '../models/connection_model.dart';

import 'package:injectable/injectable.dart';

abstract class TripRemoteDataSource {
  Future<List<ConnectionModel>> getConnections();
  Future<List<CityModel>> getCities();
}

@LazySingleton(as: TripRemoteDataSource)
class TripRemoteDataSourceImpl implements TripRemoteDataSource {
  TripRemoteDataSourceImpl(this._networkClient, @Named('baseUrl') this.baseUrl);

  final NetworkClient _networkClient;
  final Uri baseUrl;

  @override
  Future<List<ConnectionModel>> getConnections() async {
    try {
      final payload = await _networkClient.getJson(
        baseUrl.resolve('/connections'),
      );
      final rawConnections = payload['connections'];
      if (rawConnections is! List) {
        throw const AppException(
          'The connections response is missing a valid connections array.',
        );
      }
      return rawConnections
          .whereType<Map>()
          .map(
            (item) => ConnectionModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(growable: false);
    } on AppException {
      rethrow;
    } on NetworkException catch (error) {
      throw AppException(error.message);
    } catch (_) {
      throw const AppException('The connections response could not be parsed.');
    }
  }

  @override
  Future<List<CityModel>> getCities() async {
    try {
      final payload = await _networkClient.getJson(baseUrl.resolve('/cities'));
      final rawCities = payload['cities'];
      if (rawCities is! List) {
        throw const AppException(
          'The cities response is missing a valid cities array.',
        );
      }
      return rawCities
          .whereType<Map>()
          .map(
            (item) =>
                CityModel.fromJson(Map<String, dynamic>.from(item), baseUrl),
          )
          .toList(growable: false);
    } on AppException {
      rethrow;
    } on NetworkException catch (error) {
      throw AppException(error.message);
    } catch (_) {
      throw const AppException('The cities response could not be parsed.');
    }
  }
}
