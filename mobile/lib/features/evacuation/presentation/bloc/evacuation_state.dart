part of 'evacuation_bloc.dart';

abstract class EvacuationState extends Equatable {
  const EvacuationState();

  @override
  List<Object?> get props => [];
}

class EvacuationInitial extends EvacuationState {}

class EvacuationLoading extends EvacuationState {}

class EvacuationLoaded extends EvacuationState {
  final List<EvacuationPoint> points;

  const EvacuationLoaded(this.points);

  @override
  List<Object> get props => [points];
}

class EvacuationError extends EvacuationState {
  final String message;

  const EvacuationError(this.message);

  @override
  List<Object> get props => [message];
}
