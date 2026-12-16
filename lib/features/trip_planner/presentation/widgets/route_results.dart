import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/route_result.dart';
import '../state/trip_planner_bloc.dart';
import '../state/trip_planner_event.dart';
import '../state/trip_planner_state.dart';

class RouteResults extends StatelessWidget {
  const RouteResults({required this.state, super.key});

  final TripPlannerState state;

  @override
  Widget build(BuildContext context) {
    if (state.message != null && state.route == null && !state.noRoute) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.info_outline),
              const SizedBox(width: 12),
              Expanded(child: Text(state.message!)),
            ],
          ),
        ),
      );
    }
    if (state.noRoute) {
      return Card(
        color: Colors.orange.shade50,
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.not_interested),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'No route found between the selected cities.',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final selectedRoute = state.route;
    if (selectedRoute == null) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Available routes (${state.routes.length})',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: state.routes.length,
              itemBuilder: (context, index) => _RouteOption(
                route: state.routes[index],
                index: index,
                selected: index == state.selectedRouteIndex,
              ),
            ),
            const Divider(),
            Text(
              'Selected route',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            if (selectedRoute.legs.isEmpty) ...[
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('Departure and destination are the same city.'),
              ),
            ] else ...[
              for (var index = 0; index < selectedRoute.legs.length; index++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      CircleAvatar(radius: 14, child: Text('${index + 1}')),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${selectedRoute.legs[index].from} -> '
                          '${selectedRoute.legs[index].to}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Text(_formatPrice(selectedRoute.legs[index].price)),
                    ],
                  ),
                ),
            ],
            const Divider(),
            const SizedBox(height: 4),
            Text(
              'Total: ${_formatPrice(selectedRoute.totalPrice)}',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class _RouteOption extends StatelessWidget {
  const _RouteOption({
    required this.route,
    required this.index,
    required this.selected,
  });

  final RouteResult route;
  final int index;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: selected ? Theme.of(context).colorScheme.primaryContainer : null,
      child: ListTile(
        onTap: () =>
            context.read<TripPlannerBloc>().add(RouteOptionSelected(index)),
        title: Text(_routeEndpoints(route)),
        subtitle: index == 0
            ? const Align(
                alignment: Alignment.centerLeft,
                child: Chip(
                  avatar: Icon(Icons.local_offer_outlined, size: 18),
                  label: Text('Best deal'),
                  visualDensity: VisualDensity.compact,
                ),
              )
            : null,
        trailing: Text(
          _formatPrice(route.totalPrice),
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

String _routeEndpoints(RouteResult route) {
  if (route.legs.isEmpty) {
    return 'Same city - no flight required';
  }
  return '${route.legs.first.from} -> ${route.legs.last.to}';
}

String _formatPrice(double price) {
  if (price == price.roundToDouble()) {
    return price.toStringAsFixed(0);
  }
  return price.toStringAsFixed(2);
}
