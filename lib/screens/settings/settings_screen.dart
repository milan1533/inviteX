import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/neumorphic_decorations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/common/premium_icon.dart';
import '../../widgets/neumorphic/neumorphic_container.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final themeProvider = context.watch<ThemeProvider>();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Settings',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
          ),
          const SizedBox(height: 24),
          NeumorphicContainer(
            borderRadius: 24,
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _SettingsTile(
                  icon: Icons.person_rounded,
                  title: 'Profile',
                  subtitle: user?.displayName ?? '',
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.profile),
                ),
                Divider(
                  height: 28,
                  color: AppColors.glassBorder,
                ),
                _SettingsTile(
                  icon: Icons.notifications_rounded,
                  title: 'Notifications',
                  subtitle: 'Push notifications enabled',
                  onTap: () {},
                ),
                Divider(
                  height: 28,
                  color: AppColors.glassBorder,
                ),
                _SettingsTile(
                  icon: Icons.privacy_tip_rounded,
                  title: 'Privacy',
                  subtitle: 'Anonymous by design',
                  onTap: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          NeumorphicContainer(
            borderRadius: 24,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    PremiumIcon(
                      icon: Icons.palette_rounded,
                      size: 42,
                      iconSize: 20,
                      isAccent: true,
                      borderRadius: 12,
                    ),
                    const SizedBox(width: 14),
                    const Text(
                      'App Theme',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _ThemeModeButton(
                        label: 'System',
                        icon: Icons.brightness_auto_rounded,
                        isSelected:
                            themeProvider.themeMode == ThemeMode.system,
                        onTap: () =>
                            themeProvider.setThemeMode(ThemeMode.system),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ThemeModeButton(
                        label: 'Light',
                        icon: Icons.light_mode_rounded,
                        isSelected:
                            themeProvider.themeMode == ThemeMode.light,
                        onTap: () =>
                            themeProvider.setThemeMode(ThemeMode.light),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ThemeModeButton(
                        label: 'Dark',
                        icon: Icons.dark_mode_rounded,
                        isSelected:
                            themeProvider.themeMode == ThemeMode.dark,
                        onTap: () =>
                            themeProvider.setThemeMode(ThemeMode.dark),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          NeumorphicContainer(
            borderRadius: 24,
            padding: const EdgeInsets.all(20),
            onTap: () async {
              await context.read<AuthProvider>().signOut();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.login,
                  (_) => false,
                );
              }
            },
            child: Row(
              children: [
                PremiumIcon(
                  icon: Icons.logout_rounded,
                  size: 42,
                  iconSize: 20,
                  isAccent: true,
                  borderRadius: 12,
                ),
                const SizedBox(width: 14),
                const Text(
                  'Sign Out',
                  style: TextStyle(
                    color: AppColors.accent,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeModeButton extends StatelessWidget {
  const _ThemeModeButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: isSelected
            ? NeumorphicDecorations.accentButton(borderRadius: 14)
            : NeumorphicDecorations.inset(borderRadius: 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : AppColors.textSecondary,
              size: 20,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Row(
        children: [
          PremiumIcon(
            icon: icon,
            size: 42,
            iconSize: 20,
            isAccent: true,
            borderRadius: 12,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textSecondary.withValues(alpha: 0.7),
          ),
        ],
      ),
    );
  }
}
