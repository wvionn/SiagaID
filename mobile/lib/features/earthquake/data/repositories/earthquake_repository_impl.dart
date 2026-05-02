import 'package:dartz/dartz.dart';
import 'package:siagaid/core/error/exceptions.dart';
import 'package:siagaid/core/error/failures.dart';
import 'package:siagaid/features/earthquake/data/datasources/earthquake_local_datasource.dart';
import 'package:siagaid/features/earthquake/data/datasources/earthquake_remote_datasource.dart';
import 'package:siagaid/features/earthquake/data/models/earthquake_model.dart';
import 'package:siagaid/features/earthquake/domain/entities/earthquake.dart';
import 'package:siagaid/features/earthquake/domain/repositories/earthquake_repository.dart';

class EarthquakeRepositoryImpl implements EarthquakeRepository {
  final EarthquakeRemoteDataSource remoteDataSource;
  final EarthquakeLocalDataSource localDataSource;

  EarthquakeRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, List<Earthquake>>> getEarthquakes({
    double? minMagnitude,
    double? maxMagnitude,
    DateTime? startTime,
    DateTime? endTime,
    int? limit,
    int? offset,
  }) async {
    try {
      final models = await remoteDataSource.getEarthquakes(
        minMagnitude: minMagnitude,
        maxMagnitude: maxMagnitude,
        startTime: startTime,
        endTime: endTime,
        limit: limit,
        offset: offset,
      );

      // Cache the results
      await localDataSource.cacheEarthquakes(models);
      await localDataSource.updateLastSyncTimestamp(DateTime.now());

      return Right(models.map((m) => m.toEntity()).toList());
    } on ServerException catch (e) {
      // Try to return cached data on server error
      try {
        final cached = await localDataSource.getCachedEarthquakes();
        if (cached.isNotEmpty) {
          return Right(cached.map((m) => m.toEntity()).toList());
        }
      } catch (_) {}
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      // Return cached data on network error
      try {
        final cached = await localDataSource.getCachedEarthquakes();
        if (cached.isNotEmpty) {
          return Right(cached.map((m) => m.toEntity()).toList());
        }
      } catch (_) {}
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, Earthquake>> getEarthquakeById(String id) async {
    try {
      final model = await remoteDataSource.getEarthquakeById(id);
      return Right(model.toEntity());
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Earthquake>>> getCachedEarthquakes() async {
    try {
      final cached = await localDataSource.getCachedEarthquakes();
      return Right(cached.map((m) => m.toEntity()).toList());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to get cached data: $e'));
    }
  }
}
