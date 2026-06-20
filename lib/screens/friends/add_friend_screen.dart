import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/friends_provider.dart';
import '../../widgets/common/glass_background.dart';
import '../../widgets/common/premium_icon.dart';
import '../../widgets/neumorphic/neumorphic_avatar.dart';
import '../../widgets/neumorphic/neumorphic_button.dart';
import '../../widgets/neumorphic/neumorphic_container.dart';
import '../../widgets/neumorphic/neumorphic_input.dart';

class AddFriendScreen extends StatefulWidget {
  const AddFriendScreen({super.key});

  @override
  State<AddFriendScreen> createState() => _AddFriendScreenState();
}

class _AddFriendScreenState extends State<AddFriendScreen> {
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _lookup() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) return;
    await context.read<FriendsProvider>().lookupInviteCode(code);
  }

  Future<void> _connect(UserModel preview) async {
    final auth = context.read<AuthProvider>();
    final currentUser = auth.currentUser;
    if (currentUser == null) return;

    final success = await context.read<FriendsProvider>().sendFriendRequest(
          currentUser,
          preview,
        );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Friend request sent'),
          backgroundColor: AppColors.accent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      Navigator.pop(context);
    } else {
      final error = context.read<FriendsProvider>().error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error ?? 'Failed to send request'),
          backgroundColor: AppColors.accent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final friends = context.watch<FriendsProvider>();
    final preview = friends.previewUser;

    return GlassScaffold(
      appBar: AppBar(title: const Text('Add Friend')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Enter invite code',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Connect privately using a friend\'s unique code.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 28),
              NeumorphicInput(
                controller: _codeController,
                hintText: 'e.g. INVX7K',
                textCapitalization: TextCapitalization.characters,
                onSubmitted: (_) => _lookup(),
                prefixIcon: PremiumIcon(
                  icon: Icons.vpn_key_rounded,
                  size: 38,
                  iconSize: 18,
                  isAccent: true,
                  borderRadius: 10,
                ),
                suffixIcon: friends.isLoading
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : PremiumIcon(
                        icon: Icons.search_rounded,
                        size: 38,
                        iconSize: 18,
                        isAccent: true,
                        borderRadius: 10,
                        onTap: _lookup,
                      ),
              ),
              if (friends.error != null) ...[
                const SizedBox(height: 14),
                Text(
                  friends.error!,
                  style: const TextStyle(color: AppColors.accent),
                ),
              ],
              if (preview != null) ...[
                const SizedBox(height: 32),
                _FriendPreviewCard(
                  user: preview,
                  onConnect: () => _connect(preview),
                  isLoading: friends.isLoading,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FriendPreviewCard extends StatelessWidget {
  const _FriendPreviewCard({
    required this.user,
    required this.onConnect,
    required this.isLoading,
  });

  final UserModel user;
  final VoidCallback onConnect;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return NeumorphicContainer(
      borderRadius: 28,
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          NeumorphicAvatar(
            imageUrl: user.photoUrl,
            size: 88,
            showOnline: true,
            isOnline: user.isOnline,
          ),
          const SizedBox(height: 18),
          Text(
            user.displayName,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            user.inviteCode,
            style: const TextStyle(
              color: AppColors.accent,
              letterSpacing: 4,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 24),
          NeumorphicTextButton(
            label: isLoading ? 'Connecting...' : 'Send Friend Request',
            onPressed: isLoading ? null : onConnect,
            expanded: true,
          ),
        ],
      ),
    );
  }
}
