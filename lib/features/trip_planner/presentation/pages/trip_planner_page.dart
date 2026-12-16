import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../state/trip_planner_bloc.dart';
import '../state/trip_planner_event.dart';
import '../state/trip_planner_state.dart';
import '../widgets/status_view.dart';
import '../widgets/trip_planner_content.dart';

class TripPlannerPage extends StatelessWidget {
  const TripPlannerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          getIt<TripPlannerBloc>()..add(const LoadTripPlannerRequested()),
      child: const _TripPlannerView(),
    );
  }
}

class _TripPlannerView extends StatelessWidget {
  const _TripPlannerView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TUI Trip Planner'),
        actions: [
          BlocBuilder<TripPlannerBloc, TripPlannerState>(
            builder: (context, state) {
              return IconButton(
                tooltip: 'Refresh',
                onPressed: state.status == TripPlannerStatus.loading
                    ? null
                    : () => context.read<TripPlannerBloc>().add(
                        const RefreshTripPlannerRequested(),
                      ),
                icon: const Icon(Icons.refresh),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          final bloc = context.read<TripPlannerBloc>();
          bloc.add(const RefreshTripPlannerRequested());
          await bloc.stream.firstWhere(
            (state) => state.status != TripPlannerStatus.loading,
          );
        },
        child: BlocBuilder<TripPlannerBloc, TripPlannerState>(
          builder: (context, state) {
            switch (state.status) {
              case TripPlannerStatus.initial:
              case TripPlannerStatus.loading:
                return const Center(child: CircularProgressIndicator());
              case TripPlannerStatus.error:
                return StatusView(
                  icon: Icons.cloud_off,
                  title: 'Unable to load trips',
                  message: state.message ?? 'An API error occurred.',
                  actionLabel: 'Retry',
                  onAction: () => context.read<TripPlannerBloc>().add(
                    const RefreshTripPlannerRequested(),
                  ),
                );
              case TripPlannerStatus.empty:
                return StatusView(
                  icon: Icons.flight_takeoff,
                  title: 'No destinations available',
                  message:
                      state.message ??
                      'The API returned no flight connections.',
                  actionLabel: 'Retry',
                  onAction: () => context.read<TripPlannerBloc>().add(
                    const RefreshTripPlannerRequested(),
                  ),
                );
              case TripPlannerStatus.success:
                return TripPlannerContent(state: state);
            }
          },
        ),
      ),
    );
  }
}
