import 'package:flutter/material.dart';

import 'app_colors.dart';

class GlassDecorations {
  GlassDecorations._();

  static BoxDecoration panel({
    double borderRadius = 24,
    Color? tint,
    bool elevated = false,
  }) {
    final fill = tint ?? AppColors.glassFill;
    return BoxDecoration(
      borderRadius: BorderRadius.circular(borderRadius),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          fill.withValues(alpha: 0.22),
          fill.withValues(alpha: 0.10),
        ],
      ),
      border: Border.all(color: AppColors.glassBorder, width: 1.2),
      boxShadow: elevated
          ? [
              BoxShadow(
                color: AppColors.shadowDark,
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
              BoxShadow(
                color: AppColors.accentGlow.withValues(alpha: 0.15),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ]
          : [
              BoxShadow(
                color: AppColors.shadowDark.withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
    );
  }

  static BoxDecoration inset({double borderRadius = 24}) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(borderRadius),
      color: AppColors.isDark
          ? Colors.white.withValues(alpha: 0.04)
          : Colors.black.withValues(alpha: 0.03),
      border: Border.all(
        color: AppColors.isDark
            ? Colors.white.withValues(alpha: 0.06)
            : Colors.black.withValues(alpha: 0.06),
      ),
    );
  }

  static BoxDecoration accentButton({double borderRadius = 20}) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(borderRadius),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.accentLight, AppColors.accent],
      ),
      border: Border.all(
        color: Colors.white.withValues(alpha: 0.25),
        width: 1,
      ),
      boxShadow: [
        BoxShadow(
          color: AppColors.accent.withValues(alpha: 0.45),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
        BoxShadow(
          color: AppColors.accent.withValues(alpha: 0.2),
          blurRadius: 40,
          spreadRadius: -4,
        ),
      ],
    );
  }

  static BoxDecoration icon3D({
    bool isAccent = false,
    bool isActive = false,
    double borderRadius = 18,
  }) {
    if (isAccent || isActive) {
      return BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.accentLight.withValues(alpha: 0.9),
            AppColors.accent,
          ],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.5),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
          const BoxShadow(
            color: Color(0x40FFFFFF),
            blurRadius: 4,
            offset: Offset(-1, -1),
          ),
        ],
      );
    }

    return BoxDecoration(
      borderRadius: BorderRadius.circular(borderRadius),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: AppColors.isDark
            ? [
                Colors.white.withValues(alpha: 0.14),
                Colors.white.withValues(alpha: 0.05),
              ]
            : [
                Colors.white.withValues(alpha: 0.95),
                Colors.white.withValues(alpha: 0.7),
              ],
      ),
      border: Border.all(color: AppColors.glassBorder),
      boxShadow: [
        BoxShadow(
          color: AppColors.shadowDark.withValues(alpha: 0.4),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  static BoxDecoration sentBubble() {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.accentLight, AppColors.accent],
      ),
      border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      boxShadow: [
        BoxShadow(
          color: AppColors.accent.withValues(alpha: 0.35),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  static BoxDecoration receivedBubble() {
    return panel(borderRadius: 22, elevated: false);
  }

  static BoxDecoration avatarRing() {
    return BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: AppColors.isDark ? 0.18 : 0.9),
          Colors.white.withValues(alpha: AppColors.isDark ? 0.06 : 0.5),
        ],
      ),
      border: Border.all(color: AppColors.glassBorder, width: 1.5),
      boxShadow: [
        BoxShadow(
          color: AppColors.accentGlow.withValues(alpha: 0.2),
          blurRadius: 16,
        ),
      ],
    );
  }
}
