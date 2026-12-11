import 'package:flutter/material.dart';

import '../features/auth/screens/otp_verify_screen.dart';
import '../features/auth/screens/phone_login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/shell/screens/owner_shell.dart';
import '../features/splash/screens/splash_screen.dart';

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

  static Map<String, WidgetBuilder> get routes => {
        splash: (_) => const SplashScreen(),
        phoneLogin: (_) => const PhoneLoginScreen(),
        register: (_) => const RegisterScreen(),
        otpVerify: (ctx) {
          final args = ModalRoute.of(ctx)!.settings.arguments as Map<String, String>;
          return OtpVerifyScreen(phone: args['phone']!, channel: args['channel'] ?? 'whatsapp');
        },
        shell: (_) => const OwnerShell(),
      };
}
