import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers/theme_providers.dart';
import '../core/theme/app_theme.dart';
import 'routes.dart';

class HostelManageOwnerApp extends ConsumerWidget {
  const HostelManageOwnerApp({super.key});

  static const appTitle = 'Hostel Manage Owner';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      navigatorKey: AppRoutes.navigatorKey,
      title: appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      initialRoute: AppRoutes.splash,
      routes: AppRoutes.routes,
    );
  }
}
