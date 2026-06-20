import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chats_list_provider.dart';
import '../../providers/friends_provider.dart';
import '../../widgets/chat/chat_list_item.dart';
import '../../widgets/common/bottom_nav_bar.dart';
import '../../widgets/common/glass_background.dart';
import '../../widgets/common/premium_icon.dart';
import '../../widgets/common/search_bar.dart';
import '../../widgets/neumorphic/neumorphic_avatar.dart';
import '../../widgets/neumorphic/neumorphic_button.dart';
import '../friends/add_friend_screen.dart';
import '../games/games_screen.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  MainNavTab _currentTab = MainNavTab.chats;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      final user = auth.currentUser;
      if (user == null) return;

      context.read<ChatsListProvider>().listenToChats(user.id);
      context.read<FriendsProvider>().listenToFriends(user.id);
      context.read<FriendsProvider>().listenToRequests(user.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    return GlassScaffold(
      extendBody: true,
      body: SafeArea(child: _buildBody(user?.id)),
      bottomNavigationBar: InviteXBottomNav(
        currentTab: _currentTab,
        onTabSelected: (tab) {
          if (tab == MainNavTab.scan) {
            Navigator.pushNamed(context, AppRoutes.addFriend);
            return;
          }
          setState(() => _currentTab = tab);
        },
      ),
      floatingActionButton: _currentTab == MainNavTab.chats
          ? Padding(
              padding: const EdgeInsets.only(bottom: 80),
              child: NeumorphicButton(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.addFriend),
                isAccent: true,
                icon: Icons.add_rounded,
                size: 60,
                borderRadius: 20,
                child: const Icon(
                  Icons.add_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildBody(String? userId) {
    switch (_currentTab) {
      case MainNavTab.chats:
        return _ChatsTab(userId: userId);
      case MainNavTab.camera:
        return const GamesScreen();
      case MainNavTab.scan:
        return const AddFriendScreen();
      case MainNavTab.settings:
        return const SettingsScreen();
    }
  }
}

class _ChatsTab extends StatelessWidget {
  const _ChatsTab({this.userId});

  final String? userId;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final chatsProvider = context.watch<ChatsListProvider>();
    final friendsProvider = context.watch<FriendsProvider>();
    final user = auth.currentUser;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Row(
            children: [
              NeumorphicAvatar(
                imageUrl: user?.photoUrl,
                size: 48,
                onTap: () => Navigator.pushNamed(context, AppRoutes.profile),
              ),
              const Expanded(
                child: Text(
                  'Chats',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  PremiumIcon(
                    icon: Icons.person_add_alt_1_rounded,
                    size: 48,
                    iconSize: 22,
                    borderRadius: 14,
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.friendRequests),
                  ),
                  if (friendsProvider.pendingRequestCount > 0)
                    Positioned(
                      right: -4,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.accentLight, AppColors.accent],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.accent.withValues(alpha: 0.5),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Text(
                          '${friendsProvider.pendingRequestCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
          child: InviteXSearchBar(onChanged: chatsProvider.setSearchQuery),
        ),
        Expanded(
          child: chatsProvider.chats.isEmpty
              ? _EmptyChats(
                  onAddFriend: () =>
                      Navigator.pushNamed(context, AppRoutes.addFriend),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
                  itemCount: chatsProvider.chats.length,
                  itemBuilder: (context, index) {
                    final chat = chatsProvider.chats[index];
                    return ChatListItem(
                      chat: chat,
                      currentUserId: userId ?? '',
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.chat,
                          arguments: chat,
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _EmptyChats extends StatelessWidget {
  const _EmptyChats({required this.onAddFriend});

  final VoidCallback onAddFriend;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Opacity(
              opacity: 0.1,
              child: Image.asset(
                'assets/images/app_logo.png',
                width: 120,
                height: 120,
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'No conversations yet',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Connect with friends using their invite code to start chatting.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            NeumorphicButton(
              onPressed: onAddFriend,
              isAccent: true,
              borderRadius: 20,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              child: const Text(
                'Add Friend',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
