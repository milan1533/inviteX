import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/glass_decorations.dart';
import '../../core/theme/neumorphic_decorations.dart';

class NeumorphicContainer extends StatelessWidget {
  const NeumorphicContainer({
    super.key,
    required this.child,
    this.style = NeumorphicStyle.convex,
    this.borderRadius = 20,
    this.padding,
    this.margin,
    this.color,
    this.width,
    this.height,
    this.onTap,
    this.blur = 18,
  });

  final Widget child;
  final NeumorphicStyle style;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final double? width;
  final double? height;
  final VoidCallback? onTap;
  final double blur;

  @override
  Widget build(BuildContext context) {
    final decoration = switch (style) {
      NeumorphicStyle.convex => GlassDecorations.panel(
          borderRadius: borderRadius,
          tint: color,
          elevated: true,
        ),
      NeumorphicStyle.concave => GlassDecorations.inset(
          borderRadius: borderRadius,
        ),
      NeumorphicStyle.flat => BoxDecoration(
          color: color ?? AppColors.glassFill,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: AppColors.glassBorder),
        ),
    };

    Widget container = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: width,
          height: height,
          margin: margin,
          padding: padding,
          decoration: decoration,
          child: child,
        ),
      ),
    );

    if (onTap == null) return container;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        splashColor: AppColors.accent.withValues(alpha: 0.12),
        child: container,
      ),
    );
  }
}
