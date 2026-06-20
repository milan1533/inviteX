import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class OnlineIndicator extends StatelessWidget {
  const OnlineIndicator({
    super.key,
    required this.isOnline,
    this.size = 12,
  });

  final bool isOnline;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isOnline ? AppColors.onlineGreen : AppColors.textSecondary,
        border: Border.all(
          color: AppColors.primaryBackground,
          width: 2,
        ),
        boxShadow: isOnline
            ? [
                BoxShadow(
                  color: AppColors.onlineGreen.withValues(alpha: 0.5),
                  blurRadius: 6,
                ),
              ]
            : null,
      ),
    );
  }
}
