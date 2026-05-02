import 'package:siagaid/features/risk/domain/entities/risk_assessment.dart';
class RiskAssessmentModel extends RiskAssessment {
  const RiskAssessmentModel({
    required super.id,
    required super.earthquakeId,
    required super.riskLevel,
    required super.affectedAreas,
    required super.recommendedActions,
    required super.impactRadius,
    required super.analysisText,
  });

  factory RiskAssessmentModel.fromJson(Map<String, dynamic> json) {
    return RiskAssessmentModel(
      id: json['id'] as String,
      earthquakeId: json['earthquake_id'] as String,
      riskLevel: _parseRiskLevel(json['risk_level'] as String),
      affectedAreas: (json['affected_areas'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      recommendedActions: (json['recommended_actions'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      impactRadius: (json['impact_radius'] as num).toDouble(),
      analysisText: json['analysis_text'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'earthquake_id': earthquakeId,
        'risk_level': riskLevel.name,
        'affected_areas': affectedAreas,
        'recommended_actions': recommendedActions,
        'impact_radius': impactRadius,
        'analysis_text': analysisText,
      };

  static RiskLevel _parseRiskLevel(String value) {
    switch (value.toLowerCase()) {
      case 'low':
        return RiskLevel.low;
      case 'medium':
        return RiskLevel.medium;
      case 'high':
        return RiskLevel.high;
      case 'critical':
        return RiskLevel.critical;
      default:
        return RiskLevel.medium;
    }
  }

  RiskAssessment toEntity() {
    return RiskAssessment(
      id: id,
      earthquakeId: earthquakeId,
      riskLevel: riskLevel,
      affectedAreas: affectedAreas,
      recommendedActions: recommendedActions,
      impactRadius: impactRadius,
      analysisText: analysisText,
    );
  }
}
