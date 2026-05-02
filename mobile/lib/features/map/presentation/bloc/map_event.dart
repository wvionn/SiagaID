part of 'map_bloc.dart';

abstract class MapEvent extends Equatable {
  const MapEvent();

  @override
  List<Object?> get props => [];
}

class LoadMapEvent extends MapEvent {}

class UpdateUserLocationEvent extends MapEvent {}

class SetEarthquakesOnMapEvent extends MapEvent {
  final List<Earthquake> earthquakes;

  const SetEarthquakesOnMapEvent(this.earthquakes);

  @override
  List<Object?> get props => [earthquakes];
}

class SetEvacuationPointsOnMapEvent extends MapEvent {
  final List<EvacuationPoint> points;

  const SetEvacuationPointsOnMapEvent(this.points);

  @override
  List<Object?> get props => [points];
}

class CenterOnLocationEvent extends MapEvent {
  final LatLng location;
  final double zoom;

  const CenterOnLocationEvent(this.location, {this.zoom = 10.0});

  @override
  List<Object?> get props => [location, zoom];
}
