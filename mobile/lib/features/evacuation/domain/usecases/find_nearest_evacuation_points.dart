import 'package:dartz/dartz.dart';
import 'package:siagaid/core/error/failures.dart';
import 'package:siagaid/features/evacuation/domain/entities/evacuation_point.dart';
import 'package:siagaid/features/evacuation/domain/repositories/evacuation_repository.dart';

class FindNearestEvacuationPointsParams {
  final double latitude;
  final double longitude;

  const FindNearestEvacuationPointsParams({
    required this.latitude,
    required this.longitude,
  });
}

class FindNearestEvacuationPoints {
  final EvacuationRepository repository;

  FindNearestEvacuationPoints(this.repository);

  Future<Either<Failure, List<EvacuationPoint>>> call(
    FindNearestEvacuationPointsParams params,
  ) {
    return repository.findNearestPoints(
      latitude: params.latitude,
      longitude: params.longitude,
    );
  }
}
