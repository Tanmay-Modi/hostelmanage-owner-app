import 'package:flutter/material.dart';

import '../features/auth/screens/otp_verify_screen.dart';
import '../features/auth/screens/phone_login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/debug/screens/ui_kit_screen.dart';
import '../features/shell/screens/owner_shell.dart';
import '../features/splash/screens/splash_screen.dart';
import '../features/staff/screens/staff_home_screen.dart';
import '../features/staff/screens/staff_login_screen.dart';
import '../features/staff/screens/staff_otp_verify_screen.dart';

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
  static const String debugUiKit = '/debug/ui-kit';

  static Map<String, WidgetBuilder> get routes => {
        splash: (_) => const SplashScreen(),
        phoneLogin: (_) => const PhoneLoginScreen(),
        register: (_) => const RegisterScreen(),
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
        debugUiKit: (_) => const UiKitScreen(),
      };
}
