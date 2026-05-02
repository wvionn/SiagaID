part of 'earthquake_detail_bloc.dart';

abstract class EarthquakeDetailEvent extends Equatable {
  const EarthquakeDetailEvent();

  @override
  List<Object> get props => [];
}

class LoadEarthquakeDetailEvent extends EarthquakeDetailEvent {
  final String earthquakeId;

  const LoadEarthquakeDetailEvent(this.earthquakeId);

  @override
  List<Object> get props => [earthquakeId];
}
