import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}

Color statusColor(String status) {
  switch (status) {
    case 'paid':
    case 'approved':
    case 'active':
    case 'returned':
    case 'verified':
    case 'available':
    case 'resolved':
    case 'completed':
    case 'refunded':
      return AppColors.success;
    case 'held':
    case 'partially_refunded':
      return AppColors.info;
    case 'pending':
    case 'awaiting_verification':
    case 'reserved':
    case 'open':
    case 'not_submitted':
      return AppColors.warning;
    case 'overdue':
    case 'rejected':
    case 'expired':
    case 'maintenance':
      return AppColors.danger;
    case 'checked_out':
    case 'occupied':
    case 'billed':
    case 'in_progress':
    case 'checked_in':
      return AppColors.info;
    case 'closed':
      return AppColors.textSecondary;
    default:
      return AppColors.textSecondary;
  }
}
