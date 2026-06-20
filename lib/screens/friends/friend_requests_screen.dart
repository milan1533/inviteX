import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../models/friend_request_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/friends_provider.dart';
import '../../widgets/common/glass_background.dart';
import '../../widgets/neumorphic/neumorphic_avatar.dart';
import '../../widgets/neumorphic/neumorphic_button.dart';
import '../../widgets/neumorphic/neumorphic_container.dart';

class FriendRequestsScreen extends StatelessWidget {
  const FriendRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final friends = context.watch<FriendsProvider>();
    final auth = context.watch<AuthProvider>();
    final currentUser = auth.currentUser;

    return GlassScaffold(
      appBar: AppBar(title: const Text('Friend Requests')),
      body: friends.incomingRequests.isEmpty
          ? const Center(
              child: Text(
                'No pending requests',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: friends.incomingRequests.length,
              itemBuilder: (context, index) {
                final request = friends.incomingRequests[index];
                return _RequestCard(
                  request: request,
                  onAccept: () => _accept(context, request, currentUser),
                  onReject: () =>
                      context.read<FriendsProvider>().rejectRequest(request.id),
                );
              },
            ),
    );
  }

  Future<void> _accept(
    BuildContext context,
    FriendRequestModel request,
    UserModel? currentUser,
  ) async {
    if (currentUser == null) return;

    final otherUser = UserModel(
      id: request.fromUserId,
      username: '',
      displayName: request.fromUserName ?? 'User',
      password: '',
      inviteCode: '',
      photoUrl: request.fromUserPhotoUrl,
      createdAt: request.createdAt,
    );

    await context.read<FriendsProvider>().acceptRequest(
          request.id,
          currentUser,
          otherUser,
        );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.request,
    required this.onAccept,
    required this.onReject,
  });

  final FriendRequestModel request;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: NeumorphicContainer(
        borderRadius: 22,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                NeumorphicAvatar(
                  imageUrl: request.fromUserPhotoUrl,
                  size: 54,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.fromUserName ?? 'User',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      const Text(
                        'Wants to connect',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: NeumorphicTextButton(
                    label: 'Reject',
                    isAccent: false,
                    onPressed: onReject,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: NeumorphicTextButton(
                    label: 'Accept',
                    onPressed: onAccept,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
