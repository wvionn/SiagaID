import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:siagaid/features/earthquake/domain/entities/earthquake.dart';
import 'package:siagaid/features/earthquake/domain/usecases/get_earthquake_detail.dart';
import 'package:siagaid/features/risk/domain/entities/risk_assessment.dart';
import 'package:siagaid/features/risk/domain/usecases/get_risk_assessment.dart';

part 'earthquake_detail_event.dart';
part 'earthquake_detail_state.dart';

class EarthquakeDetailBloc
    extends Bloc<EarthquakeDetailEvent, EarthquakeDetailState> {
  final GetEarthquakeDetail getEarthquakeDetail;
  final GetRiskAssessment? getRiskAssessment;

  EarthquakeDetailBloc({
    required this.getEarthquakeDetail,
    this.getRiskAssessment,
  }) : super(EarthquakeDetailInitial()) {
    on<LoadEarthquakeDetailEvent>(_onLoadDetail);
  }

  Future<void> _onLoadDetail(
    LoadEarthquakeDetailEvent event,
    Emitter<EarthquakeDetailState> emit,
  ) async {
    emit(EarthquakeDetailLoading());

    final result = await getEarthquakeDetail(event.earthquakeId);

    await result.fold(
      (failure) async => emit(EarthquakeDetailError(failure.message)),
      (earthquake) async {
        // Try to load risk assessment
        RiskAssessment? risk;
        if (getRiskAssessment != null) {
          final riskResult = await getRiskAssessment!(event.earthquakeId);
          riskResult.fold(
            (_) => null, // Ignore risk assessment errors
            (assessment) => risk = assessment,
          );
        }
        emit(EarthquakeDetailLoaded(
          earthquake: earthquake,
          riskAssessment: risk,
        ));
      },
    );
  }
}
