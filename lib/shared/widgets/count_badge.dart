import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Small red count pill (spec section 4) — min 18x18, pad 0 5, radius 9,
/// `dangerFill`, white 10.5/700, 2px border matching whatever surface it
/// sits on. Used on `AppIconButton` (notification bell) and the tab bar.
class CountBadge extends StatelessWidget {
  const CountBadge({super.key, required this.count, this.borderColor});

  final int count;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    final border = borderColor ?? context.colors.surface;
    return Container(
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      padding: const EdgeInsets.symmetric(horizontal: 5),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppFixedColors.dangerSolid,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: border, width: 2),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w700),
      ),
    );
  }
}
