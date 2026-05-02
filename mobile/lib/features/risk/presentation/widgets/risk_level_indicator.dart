import 'package:flutter/material.dart';
import 'package:siagaid/features/risk/domain/entities/risk_assessment.dart';
import 'package:siagaid/shared/theme/app_colors.dart';

class RiskLevelIndicator extends StatelessWidget {
  final RiskLevel riskLevel;
  final double size;

  const RiskLevelIndicator({
    super.key,
    required this.riskLevel,
    this.size = 44,
  });

  Color get _color {
    switch (riskLevel) {
      case RiskLevel.low:
        return AppColors.riskLow;
      case RiskLevel.medium:
        return AppColors.riskMedium;
      case RiskLevel.high:
        return AppColors.riskHigh;
      case RiskLevel.critical:
        return AppColors.riskCritical;
    }
  }

  IconData get _icon {
    switch (riskLevel) {
      case RiskLevel.low:
        return Icons.check_circle_outline;
      case RiskLevel.medium:
        return Icons.info_outline;
      case RiskLevel.high:
        return Icons.warning_amber;
      case RiskLevel.critical:
        return Icons.dangerous;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _color.withOpacity(0.15),
        shape: BoxShape.circle,
        border: Border.all(color: _color, width: 2),
      ),
      child: Icon(_icon, color: _color, size: size * 0.5),
    );
  }
}
