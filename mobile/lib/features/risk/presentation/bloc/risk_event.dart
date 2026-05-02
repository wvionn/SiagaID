part of 'risk_bloc.dart';

abstract class RiskEvent extends Equatable {
  const RiskEvent();

  @override
  List<Object> get props => [];
}

class LoadRiskAssessmentEvent extends RiskEvent {
  final String earthquakeId;

  const LoadRiskAssessmentEvent(this.earthquakeId);

  @override
  List<Object> get props => [earthquakeId];
}
