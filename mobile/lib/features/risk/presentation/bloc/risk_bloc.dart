import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:siagaid/features/risk/domain/entities/risk_assessment.dart';
import 'package:siagaid/features/risk/domain/usecases/get_risk_assessment.dart';

part 'risk_event.dart';
part 'risk_state.dart';

class RiskBloc extends Bloc<RiskEvent, RiskState> {
  final GetRiskAssessment getRiskAssessment;

  RiskBloc({required this.getRiskAssessment}) : super(RiskInitial()) {
    on<LoadRiskAssessmentEvent>(_onLoadRisk);
  }

  Future<void> _onLoadRisk(
    LoadRiskAssessmentEvent event,
    Emitter<RiskState> emit,
  ) async {
    emit(RiskLoading());

    final result = await getRiskAssessment(event.earthquakeId);

    result.fold(
      (failure) => emit(RiskError(failure.message)),
      (assessment) => emit(RiskLoaded(assessment)),
    );
  }
}
