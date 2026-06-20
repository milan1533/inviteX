import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/routes/app_router.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/chats_list_provider.dart';
import 'providers/friends_provider.dart';
import 'providers/theme_provider.dart';

class InviteXApp extends StatefulWidget {
  const InviteXApp({super.key});

  @override
  State<InviteXApp> createState() => _InviteXAppState();
}

class _InviteXAppState extends State<InviteXApp> {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => FriendsProvider()),
        ChangeNotifierProvider(create: (_) => ChatsListProvider()),
      ],
      child: const _LifecycleWrapper(),
    );
  }
}

class _LifecycleWrapper extends StatefulWidget {
  const _LifecycleWrapper();

  @override
  State<_LifecycleWrapper> createState() => _LifecycleWrapperState();
}

class _LifecycleWrapperState extends State<_LifecycleWrapper>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final authProvider = context.read<AuthProvider>();
    if (state == AppLifecycleState.resumed) {
      authProvider.setOnlineStatus(true);
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      authProvider.setOnlineStatus(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'InviteX',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.themeMode,
          initialRoute: AppRoutes.splash,
          onGenerateRoute: AppRouter.onGenerateRoute,
          builder: (context, child) {
            final mode = themeProvider.themeMode;
            if (mode == ThemeMode.system) {
              AppColors.isDark =
                  MediaQuery.platformBrightnessOf(context) == Brightness.dark;
            } else {
              AppColors.isDark = mode == ThemeMode.dark;
            }
            return child!;
          },
        );
      },
    );
  }
}
