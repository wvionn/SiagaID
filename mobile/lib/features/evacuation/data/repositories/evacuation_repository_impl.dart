import 'package:dartz/dartz.dart';
import 'package:siagaid/core/error/exceptions.dart';
import 'package:siagaid/core/error/failures.dart';
import 'package:siagaid/features/evacuation/data/datasources/evacuation_remote_datasource.dart';
import 'package:siagaid/features/evacuation/domain/entities/evacuation_point.dart';
import 'package:siagaid/features/evacuation/domain/repositories/evacuation_repository.dart';

class EvacuationRepositoryImpl implements EvacuationRepository {
  final EvacuationRemoteDataSource remoteDataSource;

  EvacuationRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<EvacuationPoint>>> findNearestPoints({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final models = await remoteDataSource.findNearestPoints(
        latitude: latitude,
        longitude: longitude,
      );
      return Right(models.map((m) => m.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }
}
