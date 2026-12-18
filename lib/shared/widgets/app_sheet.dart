import 'package:flutter/material.dart';

import '../../core/icons/app_icons.dart';
import '../../core/theme/app_theme.dart';
import 'app_icon_button.dart';

/// Bottom sheet shell (spec section 4) — grab handle, optional header with
/// a title + filled X close button, radius-34 top corners, sh3 shadow, body
/// scrolls under a max-height of 92% of the screen. On tablets (>=760px)
/// it floats 24px above the bottom with all four corners rounded and a
/// 560px max width, matching spec.
///
/// Drag-to-dismiss and the scrim fade come from Flutter's own
/// `showModalBottomSheet` mechanics (`enableDrag: true`, `isDismissible:
/// true`) rather than a hand-rolled gesture detector — close to spec's
/// intent (follows finger, snaps back or dismisses) without re-implementing
/// its velocity/distance thresholds from scratch.
class AppSheet {
  const AppSheet._();

  static Future<T?> show<T>(
    BuildContext context, {
    String? title,
    required WidgetBuilder bodyBuilder,
  }) {
    final wide = MediaQuery.sizeOf(context).width >= 760;
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: context.colors.overlay,
      elevation: 0,
      useSafeArea: false,
      constraints: wide ? const BoxConstraints(maxWidth: 560) : null,
      builder: (ctx) => _AppSheetContent(title: title, bodyBuilder: bodyBuilder, wide: wide),
    );
  }
}

class _AppSheetContent extends StatelessWidget {
  const _AppSheetContent({required this.title, required this.bodyBuilder, required this.wide});

  final String? title;
  final WidgetBuilder bodyBuilder;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final radius = wide ? const BorderRadius.all(Radius.circular(28)) : const BorderRadius.vertical(top: Radius.circular(AppRadius.sheetTop));

    final content = Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.92),
      decoration: BoxDecoration(color: colors.surface, borderRadius: radius, boxShadow: AppShadows.modal),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 8, 0, 4),
            child: Container(width: 38, height: 5, decoration: BoxDecoration(color: colors.border, borderRadius: BorderRadius.circular(3))),
          ),
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text(title!, style: AppText.sheetTitle(context))),
                  AppIconButton(
                    icon: AppIconView(AppIcon.x, size: 18, stroke: 2.2, color: colors.textPrimary),
                    filled: true,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 18),
              child: bodyBuilder(context),
            ),
          ),
        ],
      ),
    );

    if (!wide) return content;
    return Padding(padding: const EdgeInsets.only(bottom: 24), child: content);
  }
}
