import 'package:dartz/dartz.dart';
import 'package:siagaid/core/error/exceptions.dart';
import 'package:siagaid/core/error/failures.dart';
import 'package:siagaid/features/risk/data/datasources/risk_remote_datasource.dart';
import 'package:siagaid/features/risk/domain/entities/risk_assessment.dart';
import 'package:siagaid/features/risk/domain/repositories/risk_repository.dart';

class RiskRepositoryImpl implements RiskRepository {
  final RiskRemoteDataSource remoteDataSource;

  RiskRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, RiskAssessment>> getRiskAssessment(
      String earthquakeId) async {
    try {
      final model = await remoteDataSource.getRiskAssessment(earthquakeId);
      return Right(model.toEntity());
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }
}
