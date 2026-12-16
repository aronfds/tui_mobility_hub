abstract class TripPlannerEvent {
  const TripPlannerEvent();
}

class LoadTripPlannerRequested extends TripPlannerEvent {
  const LoadTripPlannerRequested();
}

class RefreshTripPlannerRequested extends TripPlannerEvent {
  const RefreshTripPlannerRequested();
}

class DepartureChanged extends TripPlannerEvent {
  const DepartureChanged(this.city);

  final String city;
}

class DestinationChanged extends TripPlannerEvent {
  const DestinationChanged(this.city);

  final String city;
}

class FindRouteRequested extends TripPlannerEvent {
  const FindRouteRequested();
}

class RouteOptionSelected extends TripPlannerEvent {
  const RouteOptionSelected(this.index);

  final int index;
}
