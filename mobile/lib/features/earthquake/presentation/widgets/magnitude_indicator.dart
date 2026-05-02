import 'package:flutter/material.dart';
import 'package:siagaid/shared/theme/app_colors.dart';

class MagnitudeIndicator extends StatelessWidget {
  final double magnitude;
  final double size;

  const MagnitudeIndicator({
    super.key,
    required this.magnitude,
    this.size = 56,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColors.getMagnitudeColor(magnitude);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 12,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Center(
        child: Text(
          magnitude.toStringAsFixed(1),
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w800,
            fontSize: size * 0.35,
            fontFamily: 'Inter',
          ),
        ),
      ),
    );
  }
}
