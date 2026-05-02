import 'package:dartz/dartz.dart';
import 'package:siagaid/core/error/failures.dart';
import 'package:siagaid/features/risk/domain/entities/risk_assessment.dart';
import 'package:siagaid/features/risk/domain/repositories/risk_repository.dart';

class GetRiskAssessment {
  final RiskRepository repository;

  GetRiskAssessment(this.repository);

  Future<Either<Failure, RiskAssessment>> call(String earthquakeId) {
    return repository.getRiskAssessment(earthquakeId);
  }
}
