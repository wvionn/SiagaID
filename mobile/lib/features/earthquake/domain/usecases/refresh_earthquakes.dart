import 'package:dartz/dartz.dart';
import 'package:siagaid/core/error/failures.dart';
import 'package:siagaid/features/earthquake/domain/entities/earthquake.dart';
import 'package:siagaid/features/earthquake/domain/repositories/earthquake_repository.dart';

class RefreshEarthquakes {
  final EarthquakeRepository repository;

  RefreshEarthquakes(this.repository);

  Future<Either<Failure, List<Earthquake>>> call() {
    return repository.getEarthquakes();
  }
}
