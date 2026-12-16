import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../state/trip_planner_bloc.dart';
import '../state/trip_planner_event.dart';
import '../state/trip_planner_state.dart';
import 'city_selectors.dart';
import 'destination_carousel.dart';
import 'route_map.dart';
import 'route_results.dart';

class TripPlannerContent extends StatelessWidget {
  const TripPlannerContent({required this.state, super.key});

  final TripPlannerState state;

  @override
  Widget build(BuildContext context) {
    final cityNames = state.cities.map((city) => city.name).toList();
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DestinationCarousel(cities: state.cities),
          const SizedBox(height: 16),
          CitySelectors(
            cityNames: cityNames,
            departure: state.departure,
            destination: state.destination,
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () =>
                context.read<TripPlannerBloc>().add(const FindRouteRequested()),
            icon: const Icon(Icons.route),
            label: const Text('Find cheapest route'),
          ),
          const SizedBox(height: 16),
          RouteResults(state: state),
          const SizedBox(height: 16),
          RouteMap(
            coordinates: state.routeCoordinates,
            cityNames: state.routeCities,
          ),
          SizedBox(height: 25),
        ],
      ),
    );
  }
}
