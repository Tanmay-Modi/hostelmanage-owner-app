import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../core/theme/app_theme.dart';

/// A scroll-aware top bar (spec section B): starts transparent over the
/// screen's own in-content "large title", then fades in a blurred pill with
/// a centered title once the user scrolls past it. Replaces a plain
/// [Scaffold]+[AppBar] on screens with large-title/scrollable content —
/// currently used on Home and Tenants.
class AppScaffold extends StatefulWidget {
  const AppScaffold({
    super.key,
    this.title,
    this.largeTitle,
    required this.slivers,
    this.leading,
    this.isModal = false,
    this.actions,
    this.onRefresh,
    this.floatingActionButton,
  });

  /// Centered title shown in the bar once scrolled. If null, no fade-in
  /// title is shown (the bar itself still appears for its blur/divider).
  final String? title;

  /// The in-content "large title" widget, shown as the first sliver. When
  /// present, the bar fades in after 44px of scroll; when absent (the
  /// screen's title only ever lives in the bar), it fades in after 6px.
  final Widget? largeTitle;

  final List<Widget> slivers;
  final Widget? leading;
  final bool isModal;
  final List<Widget>? actions;
  final Future<void> Function()? onRefresh;
  final Widget? floatingActionButton;

  @override
  State<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends State<AppScaffold> {
  double _t = 0;

  double get _threshold => widget.largeTitle != null ? 44 : 6;

  bool _onScroll(ScrollNotification n) {
    final offset = n.metrics.pixels;
    final t = ((offset - _threshold) / 20).clamp(0.0, 1.0);
    if (t != _t) setState(() => _t = t);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final topPadding = MediaQuery.paddingOf(context).top;

    Widget content = NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(padding: EdgeInsets.only(top: topPadding + 44)),
          if (widget.largeTitle != null) SliverToBoxAdapter(child: widget.largeTitle),
          ...widget.slivers,
        ],
      ),
    );

    if (widget.onRefresh != null) {
      content = RefreshIndicator(onRefresh: widget.onRefresh!, child: content);
    }

    return Scaffold(
      floatingActionButton: widget.floatingActionButton,
      body: Stack(
        children: [
          content,
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 14 * _t, sigmaY: 14 * _t),
                child: Container(
                  padding: EdgeInsets.only(top: topPadding),
                  height: topPadding + 44,
                  color: colors.surface.withValues(alpha: 0.92 * _t),
                  child: Row(
                    children: [
                      widget.leading ?? _DefaultLeading(isModal: widget.isModal),
                      Expanded(
                        child: widget.title == null
                            ? const SizedBox.shrink()
                            : AnimatedOpacity(
                                opacity: _t,
                                duration: const Duration(milliseconds: 120),
                                child: Text(
                                  widget.title!,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: colors.textPrimary, fontSize: 17, fontWeight: FontWeight.w800),
                                ),
                              ),
                      ),
                      if (widget.actions != null) ...widget.actions! else const SizedBox(width: 44),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DefaultLeading extends StatelessWidget {
  const _DefaultLeading({required this.isModal});

  final bool isModal;

  @override
  Widget build(BuildContext context) {
    if (!Navigator.of(context).canPop()) return const SizedBox(width: 44);
    final colors = context.colors;
    if (isModal) {
      return SizedBox(
        width: 44,
        child: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(LucideIcons.x, color: colors.primary, size: 22),
        ),
      );
    }
    return TextButton.icon(
      onPressed: () => Navigator.of(context).pop(),
      icon: Icon(LucideIcons.chevron_left, color: colors.primary, size: 22),
      label: Text('Back', style: TextStyle(color: colors.primary, fontSize: 15, fontWeight: FontWeight.w600)),
    );
  }
}
