part of 'evacuation_bloc.dart';

abstract class EvacuationEvent extends Equatable {
  const EvacuationEvent();

  @override
  List<Object> get props => [];
}

class FindNearestPointsEvent extends EvacuationEvent {
  final double latitude;
  final double longitude;

  const FindNearestPointsEvent({
    required this.latitude,
    required this.longitude,
  });

  @override
  List<Object> get props => [latitude, longitude];
}
