import 'package:flutter/material.dart';
import '../ui/screens/auth/splash_screen.dart';

import '../ui/screens/auth/login_screen.dart';
import '../ui/screens/shell/home_shell.dart';

import '../ui/screens/chat/chat_screen.dart';
import '../ui/screens/journal/journal_list_screen.dart';
import '../ui/screens/schedule/schedule_list_screen.dart';
import '../ui/screens/analytics/analytics_screen.dart';
import '../ui/screens/settings/settings_screen.dart';

class AppRoutes {
  static final Map<String, WidgetBuilder> routes = {
    // Auth
    LoginScreen.routeName: (_) => const LoginScreen(),

    // Shell
    HomeShell.routeName: (_) => const HomeShell(),

    // Main Screens
    ChatScreen.routeName: (_) => const ChatScreen(),
    JournalListScreen.routeName: (_) => const JournalListScreen(),
    ScheduleListScreen.routeName: (_) => const ScheduleListScreen(),
    AnalyticsScreen.routeName: (_) => const AnalyticsScreen(),

    // Settings
    SettingsScreen.routeName: (_) => const SettingsScreen(),
    SplashScreen.routeName: (_) => const SplashScreen(),

  };
}
