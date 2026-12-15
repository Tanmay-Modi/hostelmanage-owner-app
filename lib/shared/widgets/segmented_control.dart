import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class SegmentedOption {
  const SegmentedOption({required this.label, required this.value});

  final String label;
  final String value;
}

/// Pill-track segmented control with a sliding active-option highlight —
/// used for the Dashboard chart-type switch and similar small pickers.
class SegmentedControl extends StatelessWidget {
  const SegmentedControl({super.key, required this.options, required this.selected, required this.onChanged});

  final List<SegmentedOption> options;
  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: colors.sunken, borderRadius: BorderRadius.circular(AppRadius.pill)),
      child: Row(
        children: options.map((option) {
          final active = option.value == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(option.value),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: active ? colors.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  boxShadow: active ? context.shadows.card : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  option.label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: active ? colors.textPrimary : colors.textSecondary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
