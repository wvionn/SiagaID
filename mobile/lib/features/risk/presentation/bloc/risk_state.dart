part of 'risk_bloc.dart';

abstract class RiskState extends Equatable {
  const RiskState();

  @override
  List<Object?> get props => [];
}

class RiskInitial extends RiskState {}

class RiskLoading extends RiskState {}

class RiskLoaded extends RiskState {
  final RiskAssessment assessment;

  const RiskLoaded(this.assessment);

  @override
  List<Object> get props => [assessment];
}

class RiskError extends RiskState {
  final String message;

  const RiskError(this.message);

  @override
  List<Object> get props => [message];
}
