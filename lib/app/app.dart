import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'routes.dart';

class HostelManageOwnerApp extends StatelessWidget {
  const HostelManageOwnerApp({super.key});

  static const appTitle = 'Hostel Manage Owner';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: AppRoutes.navigatorKey,
      title: appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.splash,
      routes: AppRoutes.routes,
    );
  }
}
