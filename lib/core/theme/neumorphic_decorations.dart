import 'package:flutter/material.dart';

import 'glass_decorations.dart';

enum NeumorphicStyle { convex, concave, flat }

/// Legacy name kept for compatibility — now renders glassmorphism styles.
class NeumorphicDecorations {
  NeumorphicDecorations._();

  static BoxDecoration convex({
    Color? color,
    double borderRadius = 20,
    double intensity = 1.0,
  }) =>
      GlassDecorations.panel(
        borderRadius: borderRadius,
        tint: color,
        elevated: intensity > 0.8,
      );

  static BoxDecoration concave({
    Color? color,
    double borderRadius = 20,
  }) =>
      GlassDecorations.inset(borderRadius: borderRadius);

  static BoxDecoration inset({double borderRadius = 20}) =>
      GlassDecorations.inset(borderRadius: borderRadius);

  static BoxDecoration accentButton({double borderRadius = 24}) =>
      GlassDecorations.accentButton(borderRadius: borderRadius);

  static BoxDecoration avatarRing({bool recessed = true}) =>
      GlassDecorations.avatarRing();

  static BoxDecoration sentMessageBubble() => GlassDecorations.sentBubble();

  static BoxDecoration receivedMessageBubble() =>
      GlassDecorations.receivedBubble();
}
