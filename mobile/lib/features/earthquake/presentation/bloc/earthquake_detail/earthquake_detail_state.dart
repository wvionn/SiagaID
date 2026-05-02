part of 'earthquake_detail_bloc.dart';

abstract class EarthquakeDetailState extends Equatable {
  const EarthquakeDetailState();

  @override
  List<Object?> get props => [];
}

class EarthquakeDetailInitial extends EarthquakeDetailState {}

class EarthquakeDetailLoading extends EarthquakeDetailState {}

class EarthquakeDetailLoaded extends EarthquakeDetailState {
  final Earthquake earthquake;
  final RiskAssessment? riskAssessment;

  const EarthquakeDetailLoaded({
    required this.earthquake,
    this.riskAssessment,
  });

  @override
  List<Object?> get props => [earthquake, riskAssessment];
}

class EarthquakeDetailError extends EarthquakeDetailState {
  final String message;

  const EarthquakeDetailError(this.message);

  @override
  List<Object> get props => [message];
}
