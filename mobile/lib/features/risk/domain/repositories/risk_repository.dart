import 'package:dartz/dartz.dart';
import 'package:siagaid/core/error/failures.dart';
import 'package:siagaid/features/risk/domain/entities/risk_assessment.dart';

abstract class RiskRepository {
  Future<Either<Failure, RiskAssessment>> getRiskAssessment(String earthquakeId);
}
