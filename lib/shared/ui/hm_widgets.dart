import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'hm_core.dart';
import '../../core/l10n/l10n.dart';

/// Colour tones used by `.t-*` tiles, `.b-*` badges.
enum Tone { indigo, blue, green, amber, red, violet, teal, slate }

extension ToneX on Tone {
  Color bg(HmPalette c) => switch (this) {
        Tone.indigo => c.primarySoft,
        Tone.blue => c.infoSoft,
        Tone.green => c.successSoft,
        Tone.amber => c.warningSoft,
        Tone.red => c.dangerSoft,
        Tone.violet => c.violetSoft,
        Tone.teal => c.tealSoft,
        Tone.slate => c.sunken,
      };
  Color fg(HmPalette c) => switch (this) {
        Tone.indigo => c.primary,
        Tone.blue => c.info,
        Tone.green => c.success,
        Tone.amber => c.warning,
        Tone.red => c.danger,
        Tone.violet => c.violet,
        Tone.teal => c.teal,
        Tone.slate => c.text2,
      };
}

// ─── Text shortcuts ────────────────────────────────────────────────────────
class T {
  const T._();
  // .label
  static TextStyle label(BuildContext ctx) => hmText(12, w: 800, ls: .06, color: ctx.c.text2);
  // .li-title / .li-sub
  static TextStyle liTitle(BuildContext ctx) => hmText(15, w: 700, height: 1.3, color: ctx.c.text);
  static TextStyle liSub(BuildContext ctx) => hmText(13, height: 1.35, color: ctx.c.text2);
  static TextStyle small(BuildContext ctx, {Color? color, double w = 400}) => hmText(13, w: w, color: color ?? ctx.c.text, height: 1.45);
  static TextStyle xs(BuildContext ctx, {Color? color, double w = 400}) => hmText(12, w: w, color: color ?? ctx.c.text, height: 1.45);
  static TextStyle muted(BuildContext ctx, {double size = 15, double w = 400}) => hmText(size, w: w, color: ctx.c.text2, height: 1.45);
  static TextStyle body(BuildContext ctx, {double w = 400, Color? color}) => hmText(15, w: w, color: color ?? ctx.c.text, height: 1.45);
  // .money-xl / .money-l
  static TextStyle moneyXl(BuildContext ctx, {Color? color}) => hmText(MediaQuery.sizeOf(ctx).width <= 360 ? 26 : 30, w: 800, ls: -.02, height: 1.1, color: color ?? ctx.c.text, tabular: true);
  static TextStyle moneyL(BuildContext ctx, {Color? color}) => hmText(20, w: 700, ls: -.02, color: color ?? ctx.c.text, tabular: true, height: 1.45);
  // .large-title
  static TextStyle largeTitle(BuildContext ctx, {double? size}) => hmText(size ?? (MediaQuery.sizeOf(ctx).width <= 360 ? 27 : 30), w: 800, ls: -.02, height: 1.12, color: ctx.c.text);
}

// ─── Surfaces ──────────────────────────────────────────────────────────────
/// `.card` (+ `.pad`).
class HmCard extends StatelessWidget {
  const HmCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.radius = AppRadius.lg, this.color, this.shadow, this.margin, this.onTap, this.border});
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double radius;
  final Color? color;
  final List<BoxShadow>? shadow;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final BoxBorder? border;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    Widget w = AnimatedContainer(
      duration: AppDurations.theme,
      curve: kEase,
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(color: color ?? c.card, borderRadius: BorderRadius.circular(radius), boxShadow: shadow ?? c.sh1, border: border),
      child: child,
    );
    if (onTap != null) w = Pressable(onTap: onTap, child: w);
    return w;
  }
}

/// `.list` — card with clipped rows separated by hairlines starting at 66px.
class HmList extends StatelessWidget {
  const HmList({super.key, required this.children, this.inset = 66, this.inSheet = false});
  final List<Widget> children;
  final double inset;
  final bool inSheet;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        // Outside border, not a spread shadow: a spread shadow keeps the
        // original corner radius and looks thicker on the corners.
        border: inSheet ? Border.all(color: c.border, strokeAlign: BorderSide.strokeAlignOutside) : null,
        boxShadow: inSheet ? null : c.sh1,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < children.length; i++)
            if (i == 0)
              children[i]
            else
              Stack(children: [
                children[i],
                Positioned(top: 0, left: inset, right: 0, child: Container(height: 1, color: c.hair)),
              ]),
        ],
      ),
    );
  }
}

/// `.li` row: 12/14 padding, min-height 60 (52 compact), gap 12.
class HmListItem extends StatelessWidget {
  const HmListItem({
    super.key,
    this.leading,
    this.title,
    this.subtitle,
    this.titleWidget,
    this.subtitleWidget,
    this.trailing,
    this.onTap,
    this.compact = false,
    this.chevron = false,
    this.alignTop = false,
    this.titleColor,
  });
  final Widget? leading;
  final String? title;
  final String? subtitle;
  final Widget? titleWidget;
  final Widget? subtitleWidget;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool compact;
  final bool chevron;
  final bool alignTop;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return PressHighlight(
      onTap: onTap,
      builder: (ctx, down) => AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        color: down ? c.card2 : c.card,
        constraints: BoxConstraints(minHeight: compact ? 52 : 60),
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: compact ? 10 : 12),
        child: Row(
          crossAxisAlignment: alignTop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (titleWidget != null) titleWidget! else if (title != null) Text(title!, style: T.liTitle(ctx).copyWith(color: titleColor), maxLines: 2, overflow: TextOverflow.ellipsis),
                  if (subtitleWidget != null) Padding(padding: const EdgeInsets.only(top: 1), child: subtitleWidget!) else if (subtitle != null && subtitle!.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 1), child: Text(subtitle!, style: T.liSub(ctx))),
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 12), trailing!],
            if (chevron) ...[const SizedBox(width: 12), HmIcon('right', size: 18, color: c.text3)],
          ],
        ),
      ),
    );
  }
}

/// `.tile` — circular icon chip (42 / sm 36 / lg 52).
class HmTile extends StatelessWidget {
  const HmTile({super.key, required this.icon, this.tone = Tone.indigo, this.size = 42, this.iconSize, this.bg, this.fg, this.child});
  final String icon;
  final Tone tone;
  final double size;
  final double? iconSize;
  final Color? bg;
  final Color? fg;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg ?? tone.bg(c), shape: BoxShape.circle),
      alignment: Alignment.center,
      child: child ?? HmIcon(icon, size: iconSize ?? (size >= 52 ? 24 : size <= 36 ? 17 : 19), color: fg ?? tone.fg(c)),
    );
  }
}

/// `.avatar` — initials on a palette colour (42 / sm 34 / lg 76).
class HmAvatar extends StatelessWidget {
  const HmAvatar({super.key, required this.name, this.index, this.size = 42, this.fontSize, this.text});
  final String name;
  final int? index;
  final double size;
  final double? fontSize;
  final String? text;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final i = index ?? avatarIndex(name);
    final fs = fontSize ?? (size >= 76 ? 26 : size <= 34 ? 12.5 : 14.5);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: c.avatarBg[i % 8], shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(text ?? initials(name), style: hmText(fs, w: 700, ls: .01, color: c.avatarFg[i % 8])),
    );
  }
}

/// `.badge` — 22px pill, 11.5px / 650, optional 12px icon.
class HmBadge extends StatelessWidget {
  const HmBadge(this.label, {super.key, this.tone = Tone.slate, this.icon, this.height = 22, this.fontSize = 11.5, this.bg, this.fg, this.padding = 8});
  final String label;
  final Tone tone;
  final String? icon;
  final double height;
  final double fontSize;
  final Color? bg;
  final Color? fg;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final col = fg ?? tone.fg(c);
    return Container(
      height: height,
      padding: EdgeInsets.symmetric(horizontal: padding),
      decoration: BoxDecoration(color: bg ?? tone.bg(c), borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[HmIcon(icon!, size: 12, sw: 2.4, color: col), const SizedBox(width: 4)],
        Text(label, style: hmText(fontSize, w: 650, ls: .01, color: col), maxLines: 1),
      ]),
    );
  }
}

/// The prototype's `STATUS` table → badge.
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key, this.label, this.height = 22});
  final String status;
  final String? label;
  final double height;

  static Map<String, (String, Tone, String)> get map => {
    'paid': (tr('Paid'), Tone.green, 'check'),
    'due': (tr('Due'), Tone.amber, 'clock'),
    'review': (tr('To check'), Tone.blue, 'clock'),
    'overdue': (tr('Overdue'), Tone.red, 'alert'),
    'left': (tr('Checked out'), Tone.slate, 'logout'),
    'unassigned': (tr('No bed'), Tone.amber, 'bed'),
    'verified': (tr('Verified'), Tone.green, 'check'),
    'pending': (tr('Pending'), Tone.amber, 'clock'),
    'missing': (tr('Missing'), Tone.red, 'alert'),
    'rejected': (tr('Rejected'), Tone.red, 'x'),
    'open': (tr('Open'), Tone.amber, 'clock'),
    'progress': (tr('In progress'), Tone.blue, 'wrench'),
    'in_progress': (tr('In progress'), Tone.blue, 'wrench'),
    'checked_out': (tr('Out now'), Tone.violet, 'exit'),
    'checked_in': (tr('Returned'), Tone.green, 'enter'),
    'completed': (tr('Completed'), Tone.green, 'check'),
    'cancelled': (tr('Cancelled'), Tone.slate, 'x'),
    'active': (tr('Active'), Tone.green, 'check'),
    'inactive': (tr('Inactive'), Tone.slate, 'info'),
    'not_submitted': (tr('Not submitted'), Tone.red, 'alert'),
    'submitted': (tr('Submitted'), Tone.amber, 'clock'),
    'resolved': (tr('Resolved'), Tone.green, 'check'),
    'approved': (tr('Approved'), Tone.green, 'check'),
    'gp_pending': (tr('Awaiting approval'), Tone.amber, 'clock'),
    'high': (tr('High'), Tone.red, 'alert'),
    'medium': (tr('Medium'), Tone.amber, 'info'),
    'low': (tr('Low'), Tone.slate, 'info'),
    'notice': (tr('On notice'), Tone.violet, 'logout'),
  };

  @override
  Widget build(BuildContext context) {
    final s = map[status] ?? (tr(status), Tone.slate, 'info');
    return HmBadge(label ?? s.$1, tone: s.$2, icon: s.$3, height: height);
  }
}

/// `.badge.concept` dashed outline tag.
class ConceptTag extends StatelessWidget {
  const ConceptTag({super.key});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return CustomPaint(
      painter: _DashedRRect(color: c.text3, radius: 999),
      child: SizedBox(height: 20, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Center(child: Text(tr('Concept'), style: hmText(10.5, w: 650, color: c.text2))))),
    );
  }
}

class _DashedRRect extends CustomPainter {
  _DashedRRect({required this.color, required this.radius, this.width = 1, this.dash = 3, this.gap = 3});
  final Color color;
  final double radius, width, dash, gap;
  @override
  void paint(Canvas canvas, Size size) {
    final rr = RRect.fromRectAndRadius((Offset.zero & size).deflate(width / 2), Radius.circular(radius.clamp(0, size.shortestSide / 2)));
    final path = Path()..addRRect(rr);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    for (final m in path.computeMetrics()) {
      double d = 0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + dash), p);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRect o) => o.color != color;
}

/// Dashed rounded border used by `.upload`, `.bed.vac`, `.bed-slot.vac`.
class DashedBorder extends StatelessWidget {
  const DashedBorder({super.key, required this.child, required this.color, this.radius = 22, this.width = 1.5, this.dash = 5, this.gap = 4});
  final Widget child;
  final Color color;
  final double radius, width, dash, gap;
  @override
  Widget build(BuildContext context) => CustomPaint(foregroundPainter: _DashedRRect(color: color, radius: radius, width: width, dash: dash, gap: gap), child: child);
}

// ─── Buttons ───────────────────────────────────────────────────────────────
enum BtnKind { primary, dark, soft, ghost, danger, dangerSolid, success, plain }

enum BtnSize { lg, md, sm }

/// `.btn` — pill, 54/48/40 high, 16/15/14px 750 weight, scale .97 on press.
class HmButton extends StatelessWidget {
  const HmButton({
    super.key,
    required this.label,
    this.onTap,
    this.kind = BtnKind.primary,
    this.size = BtnSize.lg,
    this.icon,
    this.trailingIcon,
    this.block = false,
    this.loading = false,
    this.loadingLabel,
    this.disabled = false,
    this.color,
    this.labelWidget,
    this.iconSw = 1.8,
  });
  final String label;
  final VoidCallback? onTap;
  final BtnKind kind;
  final BtnSize size;
  final String? icon;
  final String? trailingIcon;
  final bool block;
  final bool loading;
  final String? loadingLabel;
  final bool disabled;
  final Color? color;
  final Widget? labelWidget;
  final double iconSw;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final (bg, fg, shadow) = switch (kind) {
      BtnKind.primary => (c.primaryBtn, Colors.white, AppShadows.btnPrimary),
      BtnKind.dark => (c.btnDarkBg, c.btnDarkFg, const <BoxShadow>[]),
      BtnKind.soft => (c.primarySoft, c.primary, const <BoxShadow>[]),
      BtnKind.ghost => (c.card, c.text, c.sh1),
      BtnKind.danger => (c.dangerSoft, c.danger, const <BoxShadow>[]),
      BtnKind.dangerSolid => (const Color(0xFFC2362B), Colors.white, const <BoxShadow>[]),
      BtnKind.success => (const Color(0xFF1E7149), Colors.white, const <BoxShadow>[]),
      BtnKind.plain => (Colors.transparent, color ?? c.text2, const <BoxShadow>[]),
    };
    final h = switch (size) { BtnSize.lg => 54.0, BtnSize.md => 48.0, BtnSize.sm => 40.0 };
    final fs = switch (size) { BtnSize.lg => 16.0, BtnSize.md => 15.0, BtnSize.sm => 14.0 };
    final pad = size == BtnSize.sm ? 16.0 : 22.0;
    final isOff = disabled || loading;
    final iconSize = size == BtnSize.sm ? 16.0 : 18.0;
    final content = Row(
      mainAxisSize: block ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: loading
          ? [const HmSpinner(), const SizedBox(width: 8), Flexible(child: Text(loadingLabel ?? label, style: hmText(fs, w: 750, color: fg), maxLines: 1, overflow: TextOverflow.ellipsis))]
          : [
              if (icon != null) ...[HmIcon(icon!, size: iconSize, sw: iconSw, color: fg), const SizedBox(width: 8)],
              Flexible(child: labelWidget ?? Text(label, style: hmText(fs, w: 750, color: fg), maxLines: 1, overflow: TextOverflow.ellipsis)),
              if (trailingIcon != null) ...[const SizedBox(width: 8), HmIcon(trailingIcon!, size: 18, sw: 2.2, color: fg)],
            ],
    );
    return Pressable(
      scale: .97,
      onTap: isOff ? null : onTap,
      child: AnimatedOpacity(
        opacity: disabled && !loading ? .45 : 1,
        duration: AppDurations.press,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: h,
          width: block ? double.infinity : null,
          padding: EdgeInsets.symmetric(horizontal: pad),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999), boxShadow: shadow),
          alignment: Alignment.center,
          child: content,
        ),
      ),
    );
  }
}

/// `.btn .spinner` — 20px, 2.5px ring, 700ms linear spin.
class HmSpinner extends StatefulWidget {
  const HmSpinner({super.key, this.size = 20, this.width = 2.5, this.color = Colors.white});
  final double size, width;
  final Color color;
  @override
  State<HmSpinner> createState() => _HmSpinnerState();
}

class _HmSpinnerState extends State<HmSpinner> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(
        turns: _c,
        child: CustomPaint(size: Size.square(widget.size), painter: _SpinPainter(widget.color, widget.width)),
      );
}

class _SpinPainter extends CustomPainter {
  _SpinPainter(this.color, this.w);
  final Color color;
  final double w;
  @override
  void paint(Canvas canvas, Size s) {
    final r = Offset.zero & s;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w;
    canvas.drawCircle(r.center, s.width / 2 - w / 2, p..color = color.withValues(alpha: .35));
    // border-top-color: a quarter arc centred on the top
    canvas.drawArc(r.deflate(w / 2), -3 * 3.14159265 / 4, 3.14159265 / 2, false, p..color = color);
  }

  @override
  bool shouldRepaint(covariant _SpinPainter o) => o.color != color;
}

/// `.icon-btn` — 44px circle; `.filled` = card + sh-1; pressed = scale .92 + sunken.
class HmIconButton extends StatefulWidget {
  const HmIconButton({super.key, required this.icon, this.onTap, this.size = 44, this.iconSize = 20, this.sw = 1.8, this.filled = false, this.color, this.bg, this.badge, this.radius, this.badgeBorder, this.semanticLabel, this.child});
  final String icon;
  final VoidCallback? onTap;
  final double size;
  final double iconSize;
  final double sw;
  final bool filled;
  final Color? color;
  final Color? bg;
  final int? badge;
  final double? radius;
  final Color? badgeBorder;
  final String? semanticLabel;
  final Widget? child;
  @override
  State<HmIconButton> createState() => _HmIconButtonState();
}

class _HmIconButtonState extends State<HmIconButton> {
  bool _down = false;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final bg = widget.bg ?? (widget.filled ? c.card : (_down ? c.sunken : Colors.transparent));
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: widget.onTap == null ? null : (_) => setState(() => _down = true),
        onTapUp: widget.onTap == null ? null : (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? .92 : 1,
          duration: const Duration(milliseconds: 150),
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: Stack(clipBehavior: Clip.none, children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  color: widget.filled && _down ? c.sunken : bg,
                  borderRadius: BorderRadius.circular(widget.radius ?? 999),
                  boxShadow: widget.filled ? c.sh1 : null,
                ),
                alignment: Alignment.center,
                child: widget.child ?? HmIcon(widget.icon, size: widget.iconSize, sw: widget.sw, color: widget.color ?? c.text),
              ),
              if ((widget.badge ?? 0) > 0)
                Positioned(
                  top: 6 - 2,
                  right: 6 - 2,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 18 + 4),
                    height: 18 + 4,
                    padding: const EdgeInsets.symmetric(horizontal: 5 + 2),
                    decoration: BoxDecoration(color: c.dangerFill, borderRadius: BorderRadius.circular(11), border: Border.all(color: widget.badgeBorder ?? c.bg, width: 2)),
                    alignment: Alignment.center,
                    child: Text('${widget.badge}', style: hmText(10.5, w: 700, color: Colors.white, height: 1)),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// `.back-btn` — chevron + "Back" label in primary (or × for modals).
class HmBackButton extends StatefulWidget {
  const HmBackButton({super.key, this.label, this.modal = false, this.onTap});
  final String? label;
  final bool modal;
  final VoidCallback? onTap;
  @override
  State<HmBackButton> createState() => _HmBackButtonState();
}

class _HmBackButtonState extends State<HmBackButton> {
  bool _down = false;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: widget.onTap ?? () => Navigator.of(context).maybePop(),
      child: Opacity(
        opacity: _down ? .6 : 1,
        child: Container(
          height: 44,
          padding: const EdgeInsets.fromLTRB(4, 0, 10, 0),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            HmIcon(widget.modal ? 'x' : 'left', size: 26, sw: 2, color: c.primary),
            if (!widget.modal) Text(widget.label ?? tr('Back'), style: hmText(16, w: 500, color: c.primary)),
          ]),
        ),
      ),
    );
  }
}

/// `.h-sec` — section heading 19/800 with optional link on the right.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.action, this.onAction, this.trailing, this.margin = const EdgeInsets.fromLTRB(4, 26, 4, 10)});
  final String title;
  final String? action;
  final VoidCallback? onAction;
  final Widget? trailing;
  final EdgeInsets margin;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: margin,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: Text(title, style: hmText(19, w: 800, ls: -.015, color: c.text, height: 1.3))),
          if (trailing != null) trailing!,
          if (action != null)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onAction,
              child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 32), child: Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(action!, style: hmText(14, w: 600, color: c.primary)))),
            ),
        ],
      ),
    );
  }
}

/// `.label` used as a group heading (`margin:22px 4px 8px` etc.).
class GroupLabel extends StatelessWidget {
  const GroupLabel(this.text, {super.key, this.margin = const EdgeInsets.fromLTRB(4, 22, 4, 8), this.trailing});
  final String text;
  final EdgeInsets margin;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
        padding: margin,
        child: Row(children: [Expanded(child: Text(text.toUpperCase(), style: T.label(context))), if (trailing != null) trailing!]),
      );
}

/// `.kv` — key/value row with a hairline between rows.
class KvRow extends StatelessWidget {
  const KvRow(this.k, this.v, {super.key, this.value, this.first = false, this.valueColor, this.keyStyle});
  final String k;
  final String? v;
  final Widget? value;
  final bool first;
  final Color? valueColor;
  final TextStyle? keyStyle;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      decoration: BoxDecoration(border: first ? null : Border(top: BorderSide(color: c.hair))),
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(k, style: keyStyle ?? hmText(14.5, color: c.text2)),
        const SizedBox(width: 12),
        Expanded(child: Align(alignment: Alignment.centerRight, child: value ?? Text(v ?? '—', textAlign: TextAlign.right, style: hmText(14.5, w: 600, color: valueColor ?? c.text)))),
      ]),
    );
  }
}

/// A list of [KvRow]s where the first has no top border.
class KvList extends StatelessWidget {
  const KvList(this.rows, {super.key});
  final List<(String, Object?)> rows;
  @override
  Widget build(BuildContext context) => Column(children: [
        for (var i = 0; i < rows.length; i++)
          rows[i].$2 is Widget ? KvRow(rows[i].$1, null, value: rows[i].$2 as Widget, first: i == 0) : KvRow(rows[i].$1, rows[i].$2?.toString(), first: i == 0),
      ]);
}

// ─── Hero ──────────────────────────────────────────────────────────────────
/// `.hero` — 155° peach gradient card with the decorative circle (`.h-grid`).
class HeroCard extends StatelessWidget {
  const HeroCard({super.key, required this.child, this.padding = const EdgeInsets.all(20)});
  final Widget child;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: CssLinearGradient(155, [c.peach, c.peach2]),
        boxShadow: AppShadows.hero,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(children: [
        Positioned(right: -40, top: -40, child: Container(width: 180, height: 180, decoration: BoxDecoration(shape: BoxShape.circle, color: c.heroGrid))),
        Padding(padding: padding, child: child),
      ]),
    );
  }
}

/// `.hero .h-stat`.
class HeroStat extends StatelessWidget {
  const HeroStat({super.key, required this.child, this.onTap});
  final Widget child;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final w = Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: context.c.heroStat, borderRadius: BorderRadius.circular(18)),
      child: child,
    );
    return onTap == null ? w : Pressable(onTap: onTap, child: w);
  }
}

/// `.fin-tile` — 16px padded card tile (radius 24).
class FinTile extends StatelessWidget {
  const FinTile({super.key, required this.children, this.onTap, this.color, this.flat = false, this.gap = 6});
  final List<Widget> children;
  final VoidCallback? onTap;
  final Color? color;
  final bool flat;
  final double gap;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final w = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: color ?? c.card, borderRadius: BorderRadius.circular(24), boxShadow: flat ? null : c.sh1),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < children.length; i++) ...[if (i > 0 && gap > 0) SizedBox(height: gap), children[i]],
      ]),
    );
    return onTap == null ? w : Pressable(onTap: onTap, child: w);
  }
}

/// Two-column grid with equal widths (`.grid2` gap 10) built from rows so
/// children size to content.
class Grid extends StatelessWidget {
  const Grid({super.key, required this.children, this.columns = 2, this.gap = 10, this.rowGap});
  final List<Widget> children;
  final int columns;
  final double gap;
  final double? rowGap;
  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += columns) {
      final cells = <Widget>[];
      for (var j = 0; j < columns; j++) {
        if (j > 0) cells.add(SizedBox(width: gap));
        cells.add(Expanded(child: i + j < children.length ? children[i + j] : const SizedBox()));
      }
      if (rows.isNotEmpty) rows.add(SizedBox(height: rowGap ?? gap));
      rows.add(IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: cells)));
    }
    return Column(mainAxisSize: MainAxisSize.min, children: rows);
  }
}
