import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/routes.dart';
import '../../../core/providers/auth_providers.dart';
import '../../../core/providers/staff_providers.dart';
import '../../../core/theme/app_theme.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  Widget build(BuildContext context) {
    // Checked first, independently of the owner session below — a device
    // signed in as Staff lands straight in scanner mode and never touches
    // the owner bootstrap/property check at all.
    final staffTokenPresent = ref.watch(staffTokenPresentProvider);

    ref.listen<AsyncValue<bool>>(staffTokenPresentProvider, (previous, next) {
      if (next.value == true) {
        Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.staffHome, (route) => false);
      }
    });

    ref.listen<AuthState>(sessionControllerProvider, (previous, next) {
      if (staffTokenPresent.value == true) return;
      switch (next.status) {
        case AuthStatus.authenticated:
          Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.shell, (route) => false);
        case AuthStatus.unauthenticated:
          Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.phoneLogin, (route) => false);
        case AuthStatus.checking:
        case AuthStatus.offline:
          break;
      }
    });

    final state = ref.watch(sessionControllerProvider);
    final colors = context.colors;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [const Color(0xFFE2733C), colors.primary, colors.primaryDark],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppRadius.lg)),
                alignment: Alignment.center,
                child: Text('H', style: TextStyle(color: colors.primary, fontWeight: FontWeight.w800, fontSize: 28)),
              ),
              const SizedBox(height: AppSpacing.md),
              const Text('Hostel Manage', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18)),
              const SizedBox(height: AppSpacing.xl),
              if (state.status == AuthStatus.offline) ...[
                const Text('Could not reach the server.', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: AppSpacing.md),
                ElevatedButton(
                  onPressed: () => ref.read(sessionControllerProvider.notifier).retryBootstrap(),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: colors.primary),
                  child: const Text('Retry'),
                ),
              ] else
                const CircularProgressIndicator(color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}
