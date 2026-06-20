import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/glass_decorations.dart';

/// 3D-style icon with gradient depth, highlight, and soft glow.
class PremiumIcon extends StatelessWidget {
  const PremiumIcon({
    super.key,
    required this.icon,
    this.size = 48,
    this.iconSize = 22,
    this.isAccent = false,
    this.isActive = false,
    this.onTap,
    this.borderRadius = 16,
  });

  final IconData icon;
  final double size;
  final double iconSize;
  final bool isAccent;
  final bool isActive;
  final VoidCallback? onTap;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final active = isAccent || isActive;
    final content = Container(
      width: size,
      height: size,
      decoration: GlassDecorations.icon3D(
        isAccent: isAccent,
        isActive: isActive,
        borderRadius: borderRadius,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Top highlight for 3D depth
          Positioned(
            top: size * 0.12,
            left: size * 0.18,
            right: size * 0.18,
            child: Container(
              height: size * 0.12,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withValues(alpha: active ? 0.35 : 0.2),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Icon(
            icon,
            size: iconSize,
            color: active ? Colors.white : AppColors.textSecondary,
            shadows: active
                ? [
                    Shadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
        ],
      ),
    );

    if (onTap == null) return content;

    return GestureDetector(onTap: onTap, child: content);
  }
}

/// Large decorative 3D icon for empty states.
class PremiumHeroIcon extends StatelessWidget {
  const PremiumHeroIcon({
    super.key,
    required this.icon,
    this.size = 88,
  });

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            AppColors.accent.withValues(alpha: 0.25),
            AppColors.accent.withValues(alpha: 0.05),
            Colors.transparent,
          ],
        ),
      ),
      child: Center(
        child: PremiumIcon(
          icon: icon,
          size: size * 0.72,
          iconSize: size * 0.34,
          isAccent: true,
          borderRadius: size * 0.24,
        ),
      ),
    );
  }
}
