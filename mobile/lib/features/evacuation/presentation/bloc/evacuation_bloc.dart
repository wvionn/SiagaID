import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:siagaid/features/evacuation/domain/entities/evacuation_point.dart';
import 'package:siagaid/features/evacuation/domain/usecases/find_nearest_evacuation_points.dart';

part 'evacuation_event.dart';
part 'evacuation_state.dart';

class EvacuationBloc extends Bloc<EvacuationEvent, EvacuationState> {
  final FindNearestEvacuationPoints findNearestEvacuationPoints;

  EvacuationBloc({required this.findNearestEvacuationPoints})
      : super(EvacuationInitial()) {
    on<FindNearestPointsEvent>(_onFindNearest);
  }

  Future<void> _onFindNearest(
    FindNearestPointsEvent event,
    Emitter<EvacuationState> emit,
  ) async {
    emit(EvacuationLoading());

    final result = await findNearestEvacuationPoints(
      FindNearestEvacuationPointsParams(
        latitude: event.latitude,
        longitude: event.longitude,
      ),
    );

    result.fold(
      (failure) => emit(EvacuationError(failure.message)),
      (points) => emit(EvacuationLoaded(points)),
    );
  }
}
