import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/bed.dart';

Color _dotColor(BuildContext context, String? status) {
  final colors = context.colors;
  switch (status) {
    case 'occupied':
      return colors.danger;
    case 'reserved':
      return colors.warning;
    case 'maintenance':
      return colors.textTertiary;
    case 'available':
    default:
      return colors.success;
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
                decoration: BoxDecoration(color: _dotColor(context, bed.status), shape: BoxShape.circle),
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
    final colors = context.colors;
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        _LegendItem(color: colors.success, label: 'Available'),
        _LegendItem(color: colors.warning, label: 'Reserved'),
        _LegendItem(color: colors.danger, label: 'Occupied'),
        _LegendItem(color: colors.textTertiary, label: 'Maintenance'),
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
        Text(label, style: TextStyle(color: context.colors.textSecondary, fontSize: 12)),
      ],
    );
  }
}
