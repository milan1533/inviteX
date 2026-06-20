import 'package:flutter/material.dart';

class DynamicColor extends Color {
  final Color darkColor;
  final Color lightColor;

  const DynamicColor(this.darkColor, this.lightColor) : super(0);

  @override
  int get value => AppColors.isDark ? darkColor.toARGB32() : lightColor.toARGB32();
}

class AppColors {
  AppColors._();

  static bool isDark = true;

  // Deep premium backgrounds
  static const Color primaryBackground =
      DynamicColor(Color(0xFF111827), Color(0xFFF3F4F6));
  static const Color secondaryBackground =
      DynamicColor(Color(0xFF1A2236), Color(0xFFFFFFFF));

  // Glass tints
  static const Color glassFill =
      DynamicColor(Color(0x33FFFFFF), Color(0x99FFFFFF));
  static const Color glassBorder =
      DynamicColor(Color(0x24FFFFFF), Color(0x55FFFFFF));
  static const Color glassHighlight =
      DynamicColor(Color(0x18FFFFFF), Color(0x40FFFFFF));

  // Accent — vivid coral red
  static const Color accent = Color(0xFFFF4D4D);
  static const Color accentLight = Color(0xFFFF7575);
  static const Color accentGlow = Color(0x66FF4D4D);

  // Mesh gradient orbs
  static const Color orbRed = Color(0x40FF4D4D);
  static const Color orbPurple = Color(0x355B4FCF);
  static const Color orbBlue = Color(0x302563EB);
  static const Color orbLightRed = Color(0x30FF4D4D);
  static const Color orbLightBlue = Color(0x2560A5FA);

  static const Color textPrimary =
      DynamicColor(Color(0xFFFFFFFF), Color(0xFF111827));
  static const Color textSecondary =
      DynamicColor(Color(0xFFA8A8A8), Color(0xFF6B7280));
  static const Color onlineGreen = Color(0xFF34D399);

  static const Color shadowLight =
      DynamicColor(Color(0x14FFFFFF), Color(0xFFFFFFFF));
  static const Color shadowDark =
      DynamicColor(Color(0x66000000), Color(0x1A000000));
  static const Color innerShadowDark =
      DynamicColor(Color(0x40000000), Color(0x2094A3B8));
  static const Color innerShadowLight =
      DynamicColor(Color(0x0FFFFFFF), Color(0x60FFFFFF));
}
