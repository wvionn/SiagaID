import 'package:equatable/equatable.dart';

enum RiskLevel { low, medium, high, critical }

class RiskAssessment extends Equatable {
  final String id;
  final String earthquakeId;
  final RiskLevel riskLevel;
  final List<String> affectedAreas;
  final List<String> recommendedActions;
  final double impactRadius;
  final String analysisText;

  const RiskAssessment({
    required this.id,
    required this.earthquakeId,
    required this.riskLevel,
    required this.affectedAreas,
    required this.recommendedActions,
    required this.impactRadius,
    required this.analysisText,
  });

  @override
  List<Object?> get props => [
    id,
    earthquakeId,
    riskLevel,
    affectedAreas,
    recommendedActions,
    impactRadius,
    analysisText,
  ];

  // Helper method to get risk level color
  String get riskLevelColor {
    switch (riskLevel) {
      case RiskLevel.low:
        return 'green';
      case RiskLevel.medium:
        return 'yellow';
      case RiskLevel.high:
        return 'orange';
      case RiskLevel.critical:
        return 'red';
    }
  }

  // Helper method to get risk level text
  String get riskLevelText {
    switch (riskLevel) {
      case RiskLevel.low:
        return 'Rendah';
      case RiskLevel.medium:
        return 'Sedang';
      case RiskLevel.high:
        return 'Tinggi';
      case RiskLevel.critical:
        return 'Kritis';
    }
  }
}
