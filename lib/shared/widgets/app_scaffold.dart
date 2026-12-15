import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'back_button_label.dart';
import 'sticky_footer.dart';

/// A scroll-aware top bar (spec section 4): starts transparent over the
/// screen's own in-content "large title", then fades in a blurred pill with
/// a centered title once the user scrolls past it. Replaces a plain
/// [Scaffold]+[AppBar] on screens with large-title/scrollable content.
class AppScaffold extends StatefulWidget {
  const AppScaffold({
    super.key,
    this.title,
    this.subtitle,
    this.largeTitle,
    this.flush = false,
    required this.slivers,
    this.leading,
    this.backLabel = 'Back',
    this.isModal = false,
    this.actions,
    this.onRefresh,
    this.floatingActionButton,
    this.sticky,
  });

  /// Centered title shown in the bar once scrolled. If null, no fade-in
  /// title is shown (the bar itself still appears for its blur/divider).
  final String? title;

  /// Subtitle line shown directly under [largeTitle] in-content (spec's
  /// "{n} active · {vacant} beds available" pattern on Tenants, etc).
  /// Ignored if [largeTitle] is null.
  final String? subtitle;

  /// The in-content "large title" widget, shown as the first sliver. When
  /// present, the bar fades in after 44px of scroll; when absent (the
  /// screen's title only ever lives in the bar), it fades in after 6px.
  final Widget? largeTitle;

  /// Flush screens (spec: page top = safeTop+8, e.g. Home) skip the usual
  /// safeTop+52 top gap reserved for a large-title screen — the screen's
  /// own custom header controls spacing instead.
  final bool flush;

  final List<Widget> slivers;
  final Widget? leading;

  /// Label shown next to the back chevron when [leading] isn't overridden
  /// and [isModal] is false (spec's `BackButtonLabel`).
  final String backLabel;
  final bool isModal;
  final List<Widget>? actions;
  final Future<void> Function()? onRefresh;
  final Widget? floatingActionButton;

  /// Optional pinned-bottom `StickyFooter` content (e.g. a primary save
  /// button on a form screen).
  final Widget? sticky;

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
    final barHeight = topPadding + 48;
    final topGap = widget.largeTitle == null && !widget.flush ? topPadding + 52 : (widget.flush ? topPadding + 8 : barHeight);

    Widget content = NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(padding: EdgeInsets.only(top: topGap)),
          if (widget.largeTitle != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    widget.largeTitle!,
                    if (widget.subtitle != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2, bottom: 16),
                        child: Text(widget.subtitle!, style: AppText.subtitle(context)),
                      ),
                  ],
                ),
              ),
            ),
          ...widget.slivers,
        ],
      ),
    );

    if (widget.onRefresh != null) {
      content = RefreshIndicator(onRefresh: widget.onRefresh!, child: content);
    }

    if (widget.sticky != null) {
      content = Stack(
        children: [
          Positioned.fill(child: content),
          Positioned(left: 0, right: 0, bottom: 0, child: StickyFooter(child: widget.sticky!)),
        ],
      );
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
                  height: barHeight,
                  color: colors.surface.withValues(alpha: 0.92 * _t),
                  child: Row(
                    children: [
                      widget.leading ?? BackButtonLabel(label: widget.backLabel, isModal: widget.isModal),
                      Expanded(
                        child: widget.title == null
                            ? const SizedBox.shrink()
                            : Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 64),
                                child: AnimatedOpacity(
                                  opacity: _t,
                                  duration: const Duration(milliseconds: 200),
                                  child: AnimatedSlide(
                                    offset: Offset(0, (1 - _t) * 0.1),
                                    duration: const Duration(milliseconds: 200),
                                    child: Text(
                                      widget.title!,
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(color: colors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700),
                                    ),
                                  ),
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
