import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class FilterChipItem {
  const FilterChipItem({required this.label, required this.value, this.count});

  final String label;
  final String value;
  final int? count;
}

/// Horizontal-scroll filter chip row — active chip turns solid primary with
/// white text, others stay a soft sunken pill. Optional count badge per
/// chip. Used by Tenants/Gate Pass/Complaints-style filter bars in place of
/// Flutter's default [FilterChip] row.
class FilterChips extends StatelessWidget {
  const FilterChips({super.key, required this.items, required this.selected, required this.onSelected});

  final List<FilterChipItem> items;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final colors = context.colors;
          final item = items[index];
          final active = item.value == selected;
          return GestureDetector(
            onTap: () => onSelected(item.value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: active ? colors.primary : colors.sunken,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.label,
                    style: TextStyle(
                      color: active ? Colors.white : colors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  if (item.count != null) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: active ? Colors.white.withValues(alpha: 0.25) : colors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        '${item.count}',
                        style: TextStyle(
                          color: active ? Colors.white : colors.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
