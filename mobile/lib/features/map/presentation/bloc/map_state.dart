part of 'map_bloc.dart';

class MapState extends Equatable {
  final LatLng? userLocation;
  final LatLng center;
  final double zoom;
  final List<Earthquake> earthquakes;
  final List<EvacuationPoint> evacuationPoints;
  final String? errorMessage;

  const MapState({
    this.userLocation,
    this.center = const LatLng(-2.5, 118.0),
    this.zoom = 5.0,
    this.earthquakes = const [],
    this.evacuationPoints = const [],
    this.errorMessage,
  });

  MapState copyWith({
    LatLng? userLocation,
    LatLng? center,
    double? zoom,
    List<Earthquake>? earthquakes,
    List<EvacuationPoint>? evacuationPoints,
    String? errorMessage,
  }) {
    return MapState(
      userLocation: userLocation ?? this.userLocation,
      center: center ?? this.center,
      zoom: zoom ?? this.zoom,
      earthquakes: earthquakes ?? this.earthquakes,
      evacuationPoints: evacuationPoints ?? this.evacuationPoints,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        userLocation,
        center,
        zoom,
        earthquakes,
        evacuationPoints,
        errorMessage,
      ];
}
