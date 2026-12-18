import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers/prefs_provider.dart';
import '../core/theme/app_theme.dart';
import 'routes.dart';

class HostelManageOwnerApp extends ConsumerWidget {
  const HostelManageOwnerApp({super.key});

  static const appTitle = 'Hostel Manage Owner';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(uiPrefsProvider);
    final dark = prefs.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: MaterialApp(
        navigatorKey: AppRoutes.navigatorKey,
        title: appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        // `.theme-fade` — every colour transitions over 300ms ease.
        themeAnimationDuration: prefs.reduceMotion ? Duration.zero : AppDurations.theme,
        themeAnimationCurve: kEase,
        initialRoute: AppRoutes.splash,
        onGenerateRoute: AppRoutes.onGenerateRoute,
        builder: (context, child) {
          if (!prefs.reduceMotion) return child!;
          // Settings → Reduce motion: same effect as the OS setting.
          return MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: true), child: child!);
        },
      ),
    );
  }
}
