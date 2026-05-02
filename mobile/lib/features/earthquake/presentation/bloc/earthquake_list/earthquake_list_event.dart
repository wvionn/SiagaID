part of 'earthquake_list_bloc.dart';

abstract class EarthquakeListEvent extends Equatable {
  const EarthquakeListEvent();

  @override
  List<Object> get props => [];
}

class LoadEarthquakesEvent extends EarthquakeListEvent {}

class RefreshEarthquakesEvent extends EarthquakeListEvent {}
