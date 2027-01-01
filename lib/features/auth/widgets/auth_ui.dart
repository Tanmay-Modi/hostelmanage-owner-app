import 'package:flutter/material.dart';

import '../../../shared/ui/ui.dart';
import '../../../core/l10n/l10n.dart';
import '../../settings/widgets/language_picker.dart';

/// `authBg()` — two blurred orbs (fade/scale in 1.2s) and a faint grid.
class AuthBackground extends StatefulWidget {
  const AuthBackground({super.key});
  @override
  State<AuthBackground> createState() => _AuthBackgroundState();
}

class _AuthBackgroundState extends State<AuthBackground> with SingleTickerProviderStateMixin {
  // orb 1: delay .1s, orb 2: delay .1 + .25s (animation-delay overrides to .25s)
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1450))..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _orb(double delayMs, Widget child) {
    return AnimatedBuilder(
      animation: _c,
      child: child,
      builder: (_, ch) {
        final ms = _c.value * 1450 - delayMs;
        final t = kEase.transform((ms / 1200).clamp(0.0, 1.0));
        return Opacity(opacity: t, child: Transform.translate(offset: Offset(0, 10 * (1 - t)), child: Transform.scale(scale: .8 + .2 * t, child: ch)));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final sat = MediaQuery.paddingOf(context).top;
    return IgnorePointer(
      child: SizedBox(
        height: 360,
        child: ClipRect(
          child: Stack(clipBehavior: Clip.hardEdge, children: [
            Positioned(
              right: -90,
              top: -80,
              child: _orb(100, _OrbDisc(size: 260, color: const Color.fromRGBO(242, 149, 106, .42), center: const Alignment(-.4, -.4))),
            ),
            Positioned(
              left: -70,
              top: 120,
              child: _orb(250, _OrbDisc(size: 200, color: const Color.fromRGBO(239, 164, 58, .25))),
            ),
            Positioned(
              right: -34,
              top: sat - 40,
              child: Opacity(opacity: .5, child: CustomPaint(size: const Size(132, 132), painter: _GridPainter(c))),
            ),
          ]),
        ),
      ),
    );
  }
}

class _OrbDisc extends StatelessWidget {
  const _OrbDisc({required this.size, required this.color, this.center = Alignment.center});
  final double size;
  final Color color;
  final Alignment center;
  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: hmBlur(2),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          // radial-gradient(circle [at 30% 30%], c, transparent 70%) — farthest-corner sizing
          gradient: RadialGradient(center: center, radius: center == Alignment.center ? .7071 : .9899, colors: [color, color.withValues(alpha: 0)], stops: const [0, .7]),
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  _GridPainter(this.c);
  final HmPalette c;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = c.border
      ..strokeWidth = 1.2;
    for (var i = 0; i < 6; i++) {
      final v = i * 22.0 + 11;
      canvas.drawLine(Offset(v, 0), Offset(v, 132), p);
      canvas.drawLine(Offset(0, v), Offset(132, v), p);
    }
    RRect r(double x, double y) => RRect.fromRectAndRadius(Rect.fromLTWH(x, y, 22, 22), const Radius.circular(6));
    canvas.drawRRect(r(55, 33), Paint()..color = c.primarySoft);
    canvas.drawRRect(
        r(55, 33),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = c.primary.withValues(alpha: .35));
    canvas.drawRRect(r(77, 77), Paint()..color = c.successSoft);
    canvas.drawRRect(r(33, 77), Paint()..color = c.warningSoft);
  }

  @override
  bool shouldRepaint(_GridPainter old) => old.c != c;
}

/// `brandRow()`.
class BrandRow extends StatelessWidget {
  const BrandRow({super.key});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Row(children: [
      const HmLogoTile(),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Hostel Manage', style: hmText(19, w: 750, ls: -.02, height: 1.1, color: c.primary)),
          Text(tr('HOSTEL MANAGEMENT CLOUD'), maxLines: 1, overflow: TextOverflow.ellipsis, style: hmText(11.5, w: 600, ls: .06, color: c.text2)),
        ]),
      ),
      const SizedBox(width: 8),
      const LanguageButton(),
    ]);
  }
}

/// `.auth` + `.auth-inner` — full-bleed page, 22px gutters, max width 460,
/// content stretches to at least the screen height.
class AuthPage extends StatelessWidget {
  const AuthPage({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final mq = MediaQuery.of(context);
    final side = mq.size.width > 460 ? (mq.size.width - 460) / 2 : 0.0;
    return Scaffold(
      backgroundColor: c.bg,
      body: Stack(children: [
        const Positioned(top: 0, left: 0, right: 0, child: AuthBackground()),
        Positioned.fill(
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                // No LayoutBuilder here: SliverFillRemaining measures its
                // child's intrinsic height, which LayoutBuilder can't report.
                child: Padding(
                  padding: EdgeInsets.fromLTRB(side + 22, (mq.padding.top < 14 ? 14 : mq.padding.top) + 24, side + 22, mq.padding.bottom + 20),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
                ),
              ),
            ],
          ),
        ),
      ]),
    );
  }
}

/// `.auth h1` — 32/780, -.03em, line-height 1.1, margin 34 0 8.
class AuthTitle extends StatelessWidget {
  const AuthTitle(this.text, {super.key, this.top = 32});
  final String text;
  final double top;
  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(top: top, bottom: 8),
        child: Text(text, style: hmText(MediaQuery.sizeOf(context).width <= 360 ? 28 : 32, w: 780, ls: -.03, height: 1.1, color: context.c.text)),
      );
}

/// `.auth .lead` — 15.5px text-2, max 330 wide, 26px below.
class AuthLead extends StatelessWidget {
  const AuthLead({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 330),
            child: DefaultTextStyle.merge(style: hmText(15.5, color: context.c.text2, height: 1.45), child: child),
          ),
        ),
      );
}
