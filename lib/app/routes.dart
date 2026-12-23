import 'package:flutter/material.dart';

import '../features/auth/screens/otp_verify_screen.dart';
import '../features/auth/screens/phone_login_screen.dart';
import '../features/hostels/screens/opening_hostel_screen.dart';
import '../features/shell/screens/owner_shell.dart';
import '../features/splash/screens/splash_screen.dart';
import '../features/staff/screens/staff_home_screen.dart';
import '../features/staff/screens/staff_login_screen.dart';
import '../features/staff/screens/staff_otp_verify_screen.dart';
import '../features/subscription/screens/subscription_blocked_screen.dart';
import '../shared/ui/hm_scaffold.dart';

class AppRoutes {
  /// Lets [SessionController] navigate on logout without needing a
  /// `BuildContext` (it can fire from deep inside a data provider's 401
  /// handler, outside the widget tree).
  static final navigatorKey = GlobalKey<NavigatorState>();

  static const String splash = '/splash';
  static const String phoneLogin = '/login';
  static const String otpVerify = '/otp-verify';
  static const String register = '/register';
  static const String shell = '/shell';
  static const String staffLogin = '/staff-login';
  static const String staffOtpVerify = '/staff-otp-verify';
  static const String staffHome = '/staff-home';
  static const String subscriptionBlocked = '/subscription-required';
  static const String openingHostel = '/opening-hostel';

  static Map<String, WidgetBuilder> get routes => {
        subscriptionBlocked: (_) => const SubscriptionBlockedScreen(),
        openingHostel: (_) => const OpeningHostelScreen(),
        splash: (_) => const SplashScreen(),
        phoneLogin: (_) => const PhoneLoginScreen(),
        otpVerify: (ctx) {
          final args = ModalRoute.of(ctx)!.settings.arguments as Map<String, String>;
          return OtpVerifyScreen(phone: args['phone']!, channel: args['channel'] ?? 'whatsapp');
        },
        shell: (_) => const OwnerShell(),
        staffLogin: (_) => const StaffLoginScreen(),
        staffOtpVerify: (ctx) {
          final phone = ModalRoute.of(ctx)!.settings.arguments as String;
          return StaffOtpVerifyScreen(phone: phone);
        },
        staffHome: (_) => const StaffHomeScreen(),
      };

  /// Splash/login/shell swaps fade (`.screen.fade` 220ms); auth pushes use
  /// the prototype push transition.
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final b = routes[settings.name];
    if (b == null) return null;
    if (settings.name == otpVerify) {
      return HmPageRoute(builder: b, settings: settings);
    }
    return PageRouteBuilder(
      settings: settings,
      transitionDuration: AppFade.duration,
      reverseTransitionDuration: AppFade.duration,
      pageBuilder: (ctx, _, __) => b(ctx),
      transitionsBuilder: (_, a, __, child) => AppFade(animation: a, child: child),
    );
  }
}

/// `@keyframes fadeIn{from{opacity:0;transform:translateY(6px)}}` .22s ease.
class AppFade extends StatelessWidget {
  const AppFade({super.key, required this.animation, required this.child});
  static const duration = Duration(milliseconds: 220);
  final Animation<double> animation;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final a = CurvedAnimation(parent: animation, curve: Curves.ease);
    return AnimatedBuilder(
      animation: a,
      child: child,
      builder: (_, c) => Opacity(opacity: a.value, child: Transform.translate(offset: Offset(0, 6 * (1 - a.value)), child: c)),
    );
  }
}
