// ignore_for_file: prefer_initializing_formals

import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/city.dart';
import '../../domain/entities/coordinate.dart';
import '../../domain/entities/flight_connection.dart';
import '../../domain/entities/route_result.dart';
import '../../domain/usecases/find_cheapest_route.dart';
import '../../domain/usecases/get_cities.dart';
import '../../domain/usecases/get_connections.dart';
import 'trip_planner_event.dart';
import 'trip_planner_state.dart';

@injectable
class TripPlannerBloc extends Bloc<TripPlannerEvent, TripPlannerState> {
  TripPlannerBloc({
    required GetCities getCities,
    required GetConnections getConnections,
    required FindCheapestRoute findCheapestRoute,
  }) : _getCities = getCities,
       _getConnections = getConnections,
       _findCheapestRoute = findCheapestRoute,
       super(const TripPlannerState()) {
    on<LoadTripPlannerRequested>(_onLoad);
    on<RefreshTripPlannerRequested>(_onLoad);
    on<DepartureChanged>(_onDepartureChanged);
    on<DestinationChanged>(_onDestinationChanged);
    on<FindRouteRequested>(_onFindRoute);
    on<RouteOptionSelected>(_onRouteOptionSelected);
  }

  final GetCities _getCities;
  final GetConnections _getConnections;
  final FindCheapestRoute _findCheapestRoute;

  Future<void> _onLoad(
    TripPlannerEvent event,
    Emitter<TripPlannerState> emit,
  ) async {
    emit(
      state.copyWith(
        status: TripPlannerStatus.loading,
        routes: const [],
        selectedRouteIndex: null,
        routeCoordinates: const [],
        routeCities: const [],
        noRoute: false,
        message: null,
      ),
    );
    try {
      final results = await Future.wait([_getCities(), _getConnections()]);
      final citiesFromApi = results[0].cast<City>();
      final connections = results[1].cast<FlightConnection>();

      final cityNames = <String>{
        for (final city in citiesFromApi) city.name,
        for (final connection in connections) ...[
          connection.from,
          connection.to,
        ],
      }.toList()..sort();

      final cityByName = <String, City>{
        for (final city in citiesFromApi) city.name: city,
      };
      final baseUrl = Uri.parse(AppConfig.baseUrl);
      final cities = cityNames
          .map(
            (name) =>
                cityByName[name] ??
                City(
                  name: name,
                  imageUrl: baseUrl.resolve('/assets/cities/default.svg'),
                ),
          )
          .toList(growable: false);

      if (connections.isEmpty) {
        emit(
          state.copyWith(
            status: TripPlannerStatus.empty,
            cities: cities,
            connections: const [],
            departure: null,
            destination: null,
            routes: const [],
            selectedRouteIndex: null,
            routeCoordinates: const [],
            routeCities: const [],
            noRoute: false,
            message: 'No flight connections are available.',
          ),
        );
        return;
      }

      final departure = cityNames.isNotEmpty ? cityNames.first : null;
      final destination = cityNames.isEmpty
          ? null
          : (cityNames.length > 1 ? cityNames[1] : cityNames.first);
      emit(
        state.copyWith(
          status: TripPlannerStatus.success,
          cities: cities,
          connections: connections,
          departure: departure,
          destination: destination,
          routes: const [],
          selectedRouteIndex: null,
          routeCoordinates: const [],
          routeCities: const [],
          noRoute: false,
          message: null,
        ),
      );
    } on AppException catch (error) {
      emit(
        state.copyWith(
          status: TripPlannerStatus.error,
          noRoute: false,
          message: error.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: TripPlannerStatus.error,
          noRoute: false,
          message: 'Could not load trip data. Please try again.',
        ),
      );
    }
  }

  void _onDepartureChanged(
    DepartureChanged event,
    Emitter<TripPlannerState> emit,
  ) {
    emit(
      state.copyWith(
        departure: event.city,
        noRoute: false,
        route: null,
        routes: const [],
        selectedRouteIndex: null,
        routeCoordinates: const [],
        routeCities: const [],
        message: null,
      ),
    );
  }

  void _onDestinationChanged(
    DestinationChanged event,
    Emitter<TripPlannerState> emit,
  ) {
    emit(
      state.copyWith(
        destination: event.city,
        noRoute: false,
        route: null,
        routes: const [],
        selectedRouteIndex: null,
        routeCoordinates: const [],
        routeCities: const [],
        message: null,
      ),
    );
  }

  void _onFindRoute(FindRouteRequested event, Emitter<TripPlannerState> emit) {
    if (state.departure == null || state.destination == null) {
      emit(
        state.copyWith(
          noRoute: false,
          route: null,
          routes: const [],
          selectedRouteIndex: null,
          routeCoordinates: const [],
          routeCities: const [],
          message: 'Please select both a departure and destination.',
        ),
      );
      return;
    }
    try {
      final routes = _findCheapestRoute.findAll(
        connections: state.connections,
        departure: state.departure!,
        destination: state.destination!,
      );
      final route = routes.isEmpty ? null : routes.first;
      emit(
        state.copyWith(
          route: route,
          routes: routes,
          selectedRouteIndex: route == null ? null : 0,
          routeCoordinates: _mapCoordinates(route),
          routeCities: _mapCities(route),
          noRoute: route == null,
          message: route == null
              ? 'No route found between ${state.departure} and ${state.destination}.'
              : null,
        ),
      );
    } on AppException catch (error) {
      emit(
        state.copyWith(
          noRoute: false,
          route: null,
          routes: const [],
          selectedRouteIndex: null,
          routeCoordinates: const [],
          routeCities: const [],
          message: error.message,
        ),
      );
    }
  }

  void _onRouteOptionSelected(
    RouteOptionSelected event,
    Emitter<TripPlannerState> emit,
  ) {
    if (event.index < 0 || event.index >= state.routes.length) {
      return;
    }
    emit(
      state.copyWith(
        route: state.routes[event.index],
        selectedRouteIndex: event.index,
        routeCoordinates: _mapCoordinates(state.routes[event.index]),
        routeCities: _mapCities(state.routes[event.index]),
        noRoute: false,
        message: null,
      ),
    );
  }

  List<Coordinate> _mapCoordinates(RouteResult? route) {
    if (route == null || route.legs.isEmpty) {
      return const [];
    }
    return [
      route.legs.first.fromCoordinate,
      for (final leg in route.legs) leg.toCoordinate,
    ];
  }

  List<String> _mapCities(RouteResult? route) {
    if (route == null || route.legs.isEmpty) {
      return const [];
    }
    return [route.legs.first.from, for (final leg in route.legs) leg.to];
  }
}
