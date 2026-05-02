import 'package:siagaid/core/constants/api_constants.dart';
import 'package:siagaid/core/error/exceptions.dart';
import 'package:siagaid/core/network/dio_client.dart';
import 'package:siagaid/features/risk/data/models/risk_assessment_model.dart';

abstract class RiskRemoteDataSource {
  Future<RiskAssessmentModel> getRiskAssessment(String earthquakeId);
}

class RiskRemoteDataSourceImpl implements RiskRemoteDataSource {
  final DioClient _dioClient;

  RiskRemoteDataSourceImpl(this._dioClient);

  @override
  Future<RiskAssessmentModel> getRiskAssessment(String earthquakeId) async {
    try {
      final response = await _dioClient.get(
        ApiConstants.earthquakeRisk(earthquakeId),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          if (data.containsKey('data')) {
            return RiskAssessmentModel.fromJson(data['data']);
          }
          return RiskAssessmentModel.fromJson(data);
        }
        throw ServerException('Invalid response format');
      } else if (response.statusCode == 404) {
        throw NotFoundException('Risk assessment not found');
      } else {
        throw ServerException(
            'Failed to fetch risk assessment: ${response.statusCode}');
      }
    } catch (e) {
      if (e is ServerException || e is NotFoundException) rethrow;
      throw ServerException('Failed to fetch risk assessment: $e');
    }
  }
}
