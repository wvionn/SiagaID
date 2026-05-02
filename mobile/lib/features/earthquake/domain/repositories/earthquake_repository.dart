import 'package:dartz/dartz.dart';
import 'package:siagaid/core/error/failures.dart';
import 'package:siagaid/features/earthquake/domain/entities/earthquake.dart';

abstract class EarthquakeRepository {
  Future<Either<Failure, List<Earthquake>>> getEarthquakes({
    double? minMagnitude,
    double? maxMagnitude,
    DateTime? startTime,
    DateTime? endTime,
    int? limit,
    int? offset,
  });

  Future<Either<Failure, Earthquake>> getEarthquakeById(String id);

  Future<Either<Failure, List<Earthquake>>> getCachedEarthquakes();
}
