import 'package:flutter/material.dart';
import 'package:siagaid/shared/theme/app_colors.dart';

class UserLocationMarkerWidget extends StatelessWidget {
  const UserLocationMarkerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer pulse
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.info.withOpacity(0.15),
            shape: BoxShape.circle,
          ),
        ),
        // Inner dot
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: AppColors.info,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                color: AppColors.info.withOpacity(0.4),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
