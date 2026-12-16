import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../domain/entities/city.dart';
import '../state/trip_planner_bloc.dart';
import '../state/trip_planner_event.dart';

class DestinationCarousel extends StatelessWidget {
  const DestinationCarousel({required this.cities, super.key});

  final List<City> cities;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Popular destinations',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 190,
          child: PageView.builder(
            controller: PageController(viewportFraction: 0.78),
            itemCount: cities.length,
            itemBuilder: (context, index) {
              final city = cities[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => context.read<TripPlannerBloc>().add(
                      DestinationChanged(city.name),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        SvgPicture.network(
                          city.imageUrl.toString(),
                          fit: BoxFit.cover,
                          placeholderBuilder: (_) => Container(
                            color: Colors.blueGrey.shade100,
                            alignment: Alignment.center,
                            child: const Icon(Icons.location_city, size: 48),
                          ),
                        ),
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            width: double.infinity,
                            color: Colors.black54,
                            padding: const EdgeInsets.all(10),
                            child: Text(
                              city.name,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
