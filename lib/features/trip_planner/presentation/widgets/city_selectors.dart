import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../state/trip_planner_bloc.dart';
import '../state/trip_planner_event.dart';

class CitySelectors extends StatelessWidget {
  const CitySelectors({
    required this.cityNames,
    required this.departure,
    required this.destination,
    super.key,
  });

  final List<String> cityNames;
  final String? departure;
  final String? destination;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        DropdownButtonFormField<String>(
          initialValue: departure,
          decoration: const InputDecoration(
            labelText: 'Departure',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.flight_takeoff),
          ),
          items: cityNames
              .map((city) => DropdownMenuItem(value: city, child: Text(city)))
              .toList(),
          onChanged: (value) {
            if (value != null) {
              context.read<TripPlannerBloc>().add(DepartureChanged(value));
            }
          },
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: destination,
          decoration: const InputDecoration(
            labelText: 'Destination',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.flight_land),
          ),
          items: cityNames
              .map((city) => DropdownMenuItem(value: city, child: Text(city)))
              .toList(),
          onChanged: (value) {
            if (value != null) {
              context.read<TripPlannerBloc>().add(DestinationChanged(value));
            }
          },
        ),
      ],
    );
  }
}
