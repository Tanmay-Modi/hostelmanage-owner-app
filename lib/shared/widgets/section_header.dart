import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'pressable.dart';

/// Section title (19/800) with an optional trailing link (14/600 primary,
/// min height 32, tappable) or trailing muted text — spec section 4. Margin
/// 26 top / 10 bottom, 4px side inset to line up with card content below.
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.linkLabel, this.onLinkTap, this.trailingText});

  final String title;
  final String? linkLabel;
  final VoidCallback? onLinkTap;
  final String? trailingText;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 26, 4, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(title, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: -0.29, color: colors.textPrimary)),
          if (linkLabel != null)
            Pressable(
              onTap: onLinkTap,
              scale: 0.97,
              child: Container(
                constraints: const BoxConstraints(minHeight: 32),
                alignment: Alignment.centerRight,
                child: Text(linkLabel!, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: colors.primary)),
              ),
            )
          else if (trailingText != null)
            Text(trailingText!, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: colors.textSecondary)),
        ],
      ),
    );
  }
}
