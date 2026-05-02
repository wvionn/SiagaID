import 'package:dartz/dartz.dart';
import 'package:siagaid/core/error/failures.dart';
import 'package:siagaid/features/earthquake/domain/entities/earthquake.dart';
import 'package:siagaid/features/earthquake/domain/repositories/earthquake_repository.dart';

class GetEarthquakesParams {
  final double? minMagnitude;
  final double? maxMagnitude;
  final DateTime? startTime;
  final DateTime? endTime;
  final int? limit;
  final int? offset;

  const GetEarthquakesParams({
    this.minMagnitude,
    this.maxMagnitude,
    this.startTime,
    this.endTime,
    this.limit,
    this.offset,
  });
}

class GetEarthquakes {
  final EarthquakeRepository repository;

  GetEarthquakes(this.repository);

  Future<Either<Failure, List<Earthquake>>> call(GetEarthquakesParams params) {
    return repository.getEarthquakes(
      minMagnitude: params.minMagnitude,
      maxMagnitude: params.maxMagnitude,
      startTime: params.startTime,
      endTime: params.endTime,
      limit: params.limit,
      offset: params.offset,
    );
  }
}
