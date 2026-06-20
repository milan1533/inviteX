import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/glass_decorations.dart';
import '../../widgets/common/premium_icon.dart';

class NeumorphicButton extends StatefulWidget {
  const NeumorphicButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.isAccent = false,
    this.size = 52,
    this.borderRadius = 26,
    this.icon,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final bool isAccent;
  final double size;
  final double borderRadius;
  final IconData? icon;

  @override
  State<NeumorphicButton> createState() => _NeumorphicButtonState();
}

class _NeumorphicButtonState extends State<NeumorphicButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    if (widget.icon != null && widget.isAccent) {
      return PremiumIcon(
        icon: widget.icon!,
        size: widget.size,
        iconSize: widget.size * 0.46,
        isAccent: true,
        borderRadius: widget.borderRadius,
        onTap: widget.onPressed,
      );
    }

    final scale = _pressed ? 0.94 : 1.0;
    final decoration = widget.isAccent
        ? GlassDecorations.accentButton(borderRadius: widget.borderRadius)
        : GlassDecorations.icon3D(borderRadius: widget.borderRadius);

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onPressed,
      child: AnimatedScale(
        scale: scale,
        duration: const Duration(milliseconds: 120),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: widget.size,
          height: widget.size,
          decoration: decoration,
          alignment: Alignment.center,
          child: widget.child,
        ),
      ),
    );
  }
}

class NeumorphicTextButton extends StatelessWidget {
  const NeumorphicTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isAccent = true,
    this.expanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isAccent;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final button = ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: expanded ? double.infinity : null,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
              decoration: isAccent
                  ? GlassDecorations.accentButton(borderRadius: 20)
                  : GlassDecorations.panel(borderRadius: 20),
              alignment: Alignment.center,
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isAccent ? Colors.white : AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return button;
  }
}
