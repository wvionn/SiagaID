part of 'earthquake_list_bloc.dart';

abstract class EarthquakeListState extends Equatable {
  const EarthquakeListState();

  @override
  List<Object> get props => [];
}

class EarthquakeListInitial extends EarthquakeListState {}

class EarthquakeListLoading extends EarthquakeListState {}

class EarthquakeListLoaded extends EarthquakeListState {
  final List<Earthquake> earthquakes;

  const EarthquakeListLoaded(this.earthquakes);

  @override
  List<Object> get props => [earthquakes];
}

class EarthquakeListError extends EarthquakeListState {
  final String message;

  const EarthquakeListError(this.message);

  @override
  List<Object> get props => [message];
}
