import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/bed.dart';

Color _dotColor(String? status) {
  switch (status) {
    case 'occupied':
      return AppColors.danger;
    case 'reserved':
      return AppColors.warning;
    case 'maintenance':
      return AppColors.textTertiary;
    case 'available':
    default:
      return AppColors.success;
  }
}

/// Small colored-dot grid showing each bed's status at a glance — the design
/// prototype's room-card occupancy visualization. Each dot is tappable when
/// [onTapBed] is given (e.g. to jump to that bed's detail).
class BedOccupancyGrid extends StatelessWidget {
  const BedOccupancyGrid({super.key, required this.beds, this.onTapBed});

  final List<Bed> beds;
  final ValueChanged<Bed>? onTapBed;

  @override
  Widget build(BuildContext context) {
    if (beds.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final bed in beds)
          Tooltip(
            message: '${bed.bedCode} · ${bed.status ?? 'available'}',
            child: GestureDetector(
              onTap: onTapBed == null ? null : () => onTapBed!(bed),
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(color: _dotColor(bed.status), shape: BoxShape.circle),
              ),
            ),
          ),
      ],
    );
  }
}

/// Inline legend for [BedOccupancyGrid]'s dot colors.
class BedOccupancyLegend extends StatelessWidget {
  const BedOccupancyLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: const [
        _LegendItem(color: AppColors.success, label: 'Available'),
        _LegendItem(color: AppColors.warning, label: 'Reserved'),
        _LegendItem(color: AppColors.danger, label: 'Occupied'),
        _LegendItem(color: AppColors.textTertiary, label: 'Maintenance'),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
      ],
    );
  }
}
