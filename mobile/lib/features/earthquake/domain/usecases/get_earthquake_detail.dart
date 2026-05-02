import 'package:dartz/dartz.dart';
import 'package:siagaid/core/error/failures.dart';
import 'package:siagaid/features/earthquake/domain/entities/earthquake.dart';
import 'package:siagaid/features/earthquake/domain/repositories/earthquake_repository.dart';

class GetEarthquakeDetail {
  final EarthquakeRepository repository;

  GetEarthquakeDetail(this.repository);

  Future<Either<Failure, Earthquake>> call(String id) {
    return repository.getEarthquakeById(id);
  }
}
