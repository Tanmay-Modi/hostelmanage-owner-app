import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/routes.dart';
import '../../../core/providers/auth_providers.dart';
import '../../../shared/ui/ui.dart';
import '../../../core/l10n/l10n.dart';

/// Prototype `.splash` — fixed light background, logo `splashIn` (.7s
/// spring, scale .6→1), name fades up after .25s, held ~1s, then the app
/// fades in.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 750))..forward();
  bool _minElapsed = false;
  bool _navigated = false;
  Timer? _hold;
  Timer? _slowTimer;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    _hold = Timer(const Duration(milliseconds: 1000), () {
      if (!mounted) return;
      _minElapsed = true;
      _route(ref.read(sessionControllerProvider));
    });
    // A slow connection is no reason to sign in again: only say what is going on.
    _slowTimer = Timer(const Duration(seconds: 6), () {
      if (mounted && !_navigated) setState(() => _slow = true);
    });
  }

  @override
  void dispose() {
    _hold?.cancel();
    _slowTimer?.cancel();
    _c.dispose();
    super.dispose();
  }

  void _route(AuthState s) {
    if (!_minElapsed || _navigated) return;
    switch (s.status) {
      case AuthStatus.authenticated:
        _navigated = true;
        final session = ref.read(sessionControllerProvider.notifier);
        if (session.subscriptionBlockedMessage != null) {
          session.markSubscriptionBlockShown();
          Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.subscriptionBlocked, (route) => false);
        } else {
          Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.shell, (route) => false);
        }
      case AuthStatus.unauthenticated:
        _navigated = true;
        Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.phoneLogin, (route) => false);
      case AuthStatus.checking:
      case AuthStatus.offline:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(sessionControllerProvider, (previous, next) => _route(next));
    final state = ref.watch(sessionControllerProvider);
    const bg = Color(0xFFFBF6F0);

    return Scaffold(
      backgroundColor: bg,
      body: Center(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final ms = _c.value * 750;
            final logo = kSpring.transform((ms / 700).clamp(0.0, 1.0));
            final name = kEase.transform(((ms - 250) / 500).clamp(0.0, 1.0));
            return Column(mainAxisSize: MainAxisSize.min, children: [
              Opacity(
                opacity: logo.clamp(0.0, 1.0),
                child: Transform.scale(scale: .6 + .4 * logo, child: const HmLogoTile(size: 76, radius: 24, markSize: 40)),
              ),
              const SizedBox(height: 16),
              Opacity(
                opacity: name,
                child: Transform.translate(
                  offset: Offset(0, 6 * (1 - name)),
                  child: Text('Hostel Manage', textAlign: TextAlign.center, style: hmText(22, w: 750, ls: -.02, color: AppColors.primary)),
                ),
              ),
              if (_slow && state.status == AuthStatus.checking) ...[
                const SizedBox(height: 28),
                Text(tr('Still connecting. This can take a moment on a slow network.'), textAlign: TextAlign.center, style: hmText(14, color: const Color(0xFF6B5A4E))),
              ],
              if (state.status == AuthStatus.offline) ...[
                const SizedBox(height: 28),
                Text(tr('Couldn’t reach the server.'), style: hmText(14, color: const Color(0xFF6B5A4E))),
                const SizedBox(height: 14),
                HmButton(
                  label: tr('Try again'),
                  icon: 'refresh',
                  size: BtnSize.md,
                  onTap: () => ref.read(sessionControllerProvider.notifier).retryBootstrap(),
                ),
              ],
            ]);
          },
        ),
      ),
    );
  }
}
