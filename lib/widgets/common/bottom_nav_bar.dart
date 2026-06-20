import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/glass_decorations.dart';
import '../common/premium_icon.dart';

enum MainNavTab { chats, camera, scan, settings }

class InviteXBottomNav extends StatelessWidget {
  const InviteXBottomNav({
    super.key,
    required this.currentTab,
    required this.onTabSelected,
  });

  final MainNavTab currentTab;
  final ValueChanged<MainNavTab> onTabSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: GlassDecorations.panel(borderRadius: 32, elevated: true),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: Icons.chat_bubble_rounded,
                  isActive: currentTab == MainNavTab.chats,
                  onTap: () => onTabSelected(MainNavTab.chats),
                ),
                _NavItem(
                  icon: Icons.sports_esports_rounded,
                  isActive: currentTab == MainNavTab.camera,
                  onTap: () => onTabSelected(MainNavTab.camera),
                ),
                _NavItem(
                  icon: Icons.qr_code_scanner_rounded,
                  isActive: currentTab == MainNavTab.scan,
                  onTap: () => onTabSelected(MainNavTab.scan),
                ),
                _NavItem(
                  icon: Icons.settings_rounded,
                  isActive: currentTab == MainNavTab.settings,
                  onTap: () => onTabSelected(MainNavTab.settings),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PremiumIcon(
      icon: icon,
      size: 50,
      iconSize: 22,
      isActive: isActive,
      borderRadius: 16,
      onTap: onTap,
    );
  }
}
