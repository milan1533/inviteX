import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/chat_model.dart';
import '../../providers/chat_provider.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/chat/chat_screen.dart';
import '../../screens/friends/add_friend_screen.dart';
import '../../screens/friends/friend_requests_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/profile/edit_profile_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../screens/settings/settings_screen.dart';
import '../../screens/splash/splash_screen.dart';
import 'app_routes.dart';

class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return _fadeRoute(const SplashScreen(), settings);
      case AppRoutes.login:
        return _fadeRoute(const LoginScreen(), settings);
      case AppRoutes.home:
        return _fadeRoute(const HomeScreen(), settings);
      case AppRoutes.addFriend:
        return _slideRoute(const AddFriendScreen(), settings);
      case AppRoutes.friendRequests:
        return _slideRoute(const FriendRequestsScreen(), settings);
      case AppRoutes.chat:
        final chat = settings.arguments as ChatModel;
        return _slideRoute(
          ChangeNotifierProvider(
            create: (_) => ChatProvider(),
            child: ChatScreen(chat: chat),
          ),
          settings,
        );
      case AppRoutes.profile:
        return _slideRoute(const ProfileScreen(), settings);
      case AppRoutes.editProfile:
        return _slideRoute(const EditProfileScreen(), settings);
      case AppRoutes.settings:
        return _slideRoute(const SettingsScreen(), settings);
      default:
        return _fadeRoute(const SplashScreen(), settings);
    }
  }

  static PageRoute<void> _fadeRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder<void>(
      settings: settings,
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }

  static PageRoute<void> _slideRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder<void>(
      settings: settings,
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) {
        final offsetAnimation = Tween<Offset>(
          begin: const Offset(0.05, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        ));
        return SlideTransition(
          position: offsetAnimation,
          child: FadeTransition(opacity: animation, child: child),
        );
      },
    );
  }
}
