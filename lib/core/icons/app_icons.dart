import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

part 'app_icon_paths.g.dart';

/// Every icon key the design spec ports from the prototype's `ICONS` object
/// (spec section 3) — exact 24x24 Lucide-style outline paths, so per-instance
/// stroke width actually works (unlike an icon font).
enum AppIcon {
  home, users, wallet, ops, grid, search, bell, right, left, down, up, plus, x, check,
  userPlus, userCheck, userMinus, user, bed, door, send, qr, chart, idcard, alert, msg,
  chat, sms, phone, food, wrench, gear, building, pin, calendar, clock, file, upload,
  download, filter, sort, moon, sun, logout, login, shield, help, receipt, rupee,
  trendUp, trendDown, more, edit, trash, wifiOff, refresh, eye, camera, image,
  arrowRight, arrowUR, arrowDL, key, briefcase, vault, card, cash, bank, upi, snow,
  zap, checkCircle, xCircle, info, globe, lock, swap, layers, history, megaphone,
  share, mail, pie, sparkle, exit, enter, list, coffee, sunrise, sunset, ticket,
}

String _keyOf(AppIcon icon) => icon.name;

/// Renders a ported prototype icon with exact per-instance stroke-width
/// control (spec section 3's size/stroke table), via `flutter_svg` instead of
/// an icon font. Use instead of `Icon(LucideIcons.*)` in rebuilt screens.
class AppIconView extends StatelessWidget {
  const AppIconView(this.icon, {super.key, this.size = 20, this.stroke = 1.8, this.color});

  final AppIcon icon;
  final double size;
  final double stroke;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final resolvedColor = color ?? IconTheme.of(context).color ?? Theme.of(context).colorScheme.onSurface;
    final inner = kAppIconPaths[_keyOf(icon)] ?? '';
    final svg = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" '
        'stroke="#000" stroke-width="$stroke" stroke-linecap="round" stroke-linejoin="round">$inner</svg>';
    return SvgPicture.string(
      svg,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(resolvedColor, BlendMode.srcIn),
    );
  }
}

/// `AppLogo(size)` — the rounded-square gradient house glyph (spec section 3).
/// Used on Splash/Login/OTP/Register instead of the app's two current ad hoc
/// "H"-text logo renderings (which this replaces once those screens are
/// rebuilt in Phase E).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 48});

  final double size;

  @override
  Widget build(BuildContext context) {
    final radius = size >= 76 ? 24.0 : 17.0;
    final glyphSize = size >= 76 ? 40.0 : 28.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: const LinearGradient(
          begin: Alignment(-0.5, -1),
          end: Alignment(0.5, 1),
          colors: [Color(0xFFE2733C), Color(0xFFB4461A)],
        ),
        boxShadow: const [
          BoxShadow(color: Color(0xBFBF4E1E), blurRadius: 24, offset: Offset(0, 10), spreadRadius: -10),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 1,
            left: size * 0.1,
            right: size * 0.1,
            child: Container(height: 1, color: Colors.white.withValues(alpha: 0.3)),
          ),
          SizedBox(
            width: glyphSize,
            height: glyphSize,
            child: SvgPicture.string(
              '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32" fill="none">'
              '<path d="M6 14.5 16 6l10 8.5V26a1.5 1.5 0 0 1-1.5 1.5h-17A1.5 1.5 0 0 1 6 26Z" fill="rgba(255,255,255,.14)" stroke="#fff" stroke-width="2.2" stroke-linejoin="round"/>'
              '<path d="M11 27.5v-6.5a1.5 1.5 0 0 1 1.5-1.5h7a1.5 1.5 0 0 1 1.5 1.5v6.5" stroke="#fff" stroke-width="2.2"/>'
              '<path d="M11 23.5h10" stroke="#FFD3B6" stroke-width="2.2"/>'
              '<circle cx="16" cy="14.5" r="2.2" fill="#FFD3B6"/>'
              '</svg>',
            ),
          ),
        ],
      ),
    );
  }
}
