import 'package:dartz/dartz.dart';
import 'package:siagaid/core/error/failures.dart';
import 'package:siagaid/features/evacuation/domain/entities/evacuation_point.dart';

abstract class EvacuationRepository {
  Future<Either<Failure, List<EvacuationPoint>>> findNearestPoints({
    required double latitude,
    required double longitude,
  });
}
