import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class MalfoofLogo extends StatelessWidget {
  const MalfoofLogo({
    super.key,
    this.size = 64,
    this.borderRadius = 18,
  });

  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.orange,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: AppColors.orange.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        'م',
        style: TextStyle(
          color: AppColors.white,
          fontSize: size * 0.56,
          fontWeight: FontWeight.w900,
          height: 1.0,
        ),
      ),
    );
  }
}
