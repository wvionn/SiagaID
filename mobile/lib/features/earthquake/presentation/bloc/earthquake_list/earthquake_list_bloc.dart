import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:siagaid/features/earthquake/domain/entities/earthquake.dart';
import 'package:siagaid/features/earthquake/domain/usecases/get_earthquakes.dart';

part 'earthquake_list_event.dart';
part 'earthquake_list_state.dart';

class EarthquakeListBloc
    extends Bloc<EarthquakeListEvent, EarthquakeListState> {
  final GetEarthquakes getEarthquakes;

  EarthquakeListBloc({required this.getEarthquakes})
    : super(EarthquakeListInitial()) {
    on<LoadEarthquakesEvent>(_onLoadEarthquakes);
    on<RefreshEarthquakesEvent>(_onRefreshEarthquakes);
  }

  Future<void> _onLoadEarthquakes(
    LoadEarthquakesEvent event,
    Emitter<EarthquakeListState> emit,
  ) async {
    emit(EarthquakeListLoading());

    final result = await getEarthquakes(const GetEarthquakesParams());

    result.fold(
      (failure) => emit(EarthquakeListError(failure.message)),
      (earthquakes) => emit(EarthquakeListLoaded(earthquakes)),
    );
  }

  Future<void> _onRefreshEarthquakes(
    RefreshEarthquakesEvent event,
    Emitter<EarthquakeListState> emit,
  ) async {
    final result = await getEarthquakes(const GetEarthquakesParams());

    result.fold(
      (failure) => emit(EarthquakeListError(failure.message)),
      (earthquakes) => emit(EarthquakeListLoaded(earthquakes)),
    );
  }
}
