import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';
import 'package:siagaid/features/earthquake/domain/entities/earthquake.dart';
import 'package:siagaid/features/evacuation/domain/entities/evacuation_point.dart';
import 'package:siagaid/features/map/domain/usecases/get_user_location.dart';

part 'map_event.dart';
part 'map_state.dart';

class MapBloc extends Bloc<MapEvent, MapState> {
  final GetUserLocation getUserLocation;

  MapBloc({required this.getUserLocation}) : super(const MapState()) {
    on<LoadMapEvent>(_onLoadMap);
    on<UpdateUserLocationEvent>(_onUpdateLocation);
    on<SetEarthquakesOnMapEvent>(_onSetEarthquakes);
    on<SetEvacuationPointsOnMapEvent>(_onSetEvacuationPoints);
    on<CenterOnLocationEvent>(_onCenterOnLocation);
  }

  Future<void> _onLoadMap(
    LoadMapEvent event,
    Emitter<MapState> emit,
  ) async {
    final result = await getUserLocation();
    result.fold(
      (_) => null,
      (position) => emit(state.copyWith(
        userLocation: LatLng(position.latitude, position.longitude),
        center: LatLng(position.latitude, position.longitude),
        zoom: 10.0,
      )),
    );
  }

  Future<void> _onUpdateLocation(
    UpdateUserLocationEvent event,
    Emitter<MapState> emit,
  ) async {
    final result = await getUserLocation();
    result.fold(
      (failure) => emit(state.copyWith(errorMessage: failure.message)),
      (position) => emit(state.copyWith(
        userLocation: LatLng(position.latitude, position.longitude),
      )),
    );
  }

  void _onSetEarthquakes(
    SetEarthquakesOnMapEvent event,
    Emitter<MapState> emit,
  ) {
    emit(state.copyWith(earthquakes: event.earthquakes));
  }

  void _onSetEvacuationPoints(
    SetEvacuationPointsOnMapEvent event,
    Emitter<MapState> emit,
  ) {
    emit(state.copyWith(evacuationPoints: event.points));
  }

  void _onCenterOnLocation(
    CenterOnLocationEvent event,
    Emitter<MapState> emit,
  ) {
    emit(state.copyWith(center: event.location, zoom: event.zoom));
  }
}
