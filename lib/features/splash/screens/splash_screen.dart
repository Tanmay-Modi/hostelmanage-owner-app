import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/routes.dart';
import '../../../core/providers/auth_providers.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(sessionControllerProvider, (previous, next) {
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

    return Scaffold(
      body: Center(
        child: state.status == AuthStatus.offline
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Could not reach the server.'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => ref.read(sessionControllerProvider.notifier).retryBootstrap(),
                    child: const Text('Retry'),
                  ),
                ],
              )
            : const CircularProgressIndicator(),
      ),
    );
  }
}
