// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:get_it/get_it.dart' as _i174;
import 'package:http/http.dart' as _i519;
import 'package:injectable/injectable.dart' as _i526;
import 'package:tui_flutter_app/core/di/injection.dart' as _i312;
import 'package:tui_flutter_app/core/network/http_network_client.dart' as _i16;
import 'package:tui_flutter_app/core/network/network_client.dart' as _i60;
import 'package:tui_flutter_app/features/trip_planner/data/datasources/trip_remote_data_source.dart'
    as _i91;
import 'package:tui_flutter_app/features/trip_planner/data/repositories/trip_repository_impl.dart'
    as _i87;
import 'package:tui_flutter_app/features/trip_planner/domain/repositories/trip_repository.dart'
    as _i36;
import 'package:tui_flutter_app/features/trip_planner/domain/usecases/find_cheapest_route.dart'
    as _i865;
import 'package:tui_flutter_app/features/trip_planner/domain/usecases/get_cities.dart'
    as _i38;
import 'package:tui_flutter_app/features/trip_planner/domain/usecases/get_connections.dart'
    as _i73;
import 'package:tui_flutter_app/features/trip_planner/presentation/state/trip_planner_bloc.dart'
    as _i435;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    gh.lazySingleton<_i519.Client>(() => registerModule.httpClient);
    gh.lazySingleton<_i865.FindCheapestRoute>(
      () => const _i865.FindCheapestRoute(),
    );
    gh.factory<Uri>(() => registerModule.baseUrl, instanceName: 'baseUrl');
    gh.lazySingleton<_i60.NetworkClient>(
      () => _i16.HttpNetworkClient(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i91.TripRemoteDataSource>(
      () => _i91.TripRemoteDataSourceImpl(
        gh<_i60.NetworkClient>(),
        gh<Uri>(instanceName: 'baseUrl'),
      ),
    );
    gh.lazySingleton<_i36.TripRepository>(
      () => _i87.TripRepositoryImpl(gh<_i91.TripRemoteDataSource>()),
    );
    gh.lazySingleton<_i38.GetCities>(
      () => _i38.GetCities(gh<_i36.TripRepository>()),
    );
    gh.lazySingleton<_i73.GetConnections>(
      () => _i73.GetConnections(gh<_i36.TripRepository>()),
    );
    gh.factory<_i435.TripPlannerBloc>(
      () => _i435.TripPlannerBloc(
        getCities: gh<_i38.GetCities>(),
        getConnections: gh<_i73.GetConnections>(),
        findCheapestRoute: gh<_i865.FindCheapestRoute>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i312.RegisterModule {}
