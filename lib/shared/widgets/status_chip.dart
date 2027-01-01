import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../ui/ui.dart' show HmBadge, StatusBadge, Tone;
import '../../core/l10n/l10n.dart';

/// Older status pill API, now the prototype's `.badge`.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final key = label.toLowerCase().replaceAll(' ', '_');
    final known = StatusBadge.map[key];
    if (known != null) return StatusBadge(key);
    final pretty = label.isEmpty ? label : (label[0].toUpperCase() + label.substring(1)).replaceAll('_', ' ');
    return HmBadge(tr(pretty), tone: _toneOf(color));
  }

  static Tone _toneOf(Color c) {
    if (c == AppColors.successFill) return Tone.green;
    if (c == AppColors.warningFill) return Tone.amber;
    if (c == AppColors.dangerFill || c == AppColors.danger) return Tone.red;
    if (c == AppColors.info) return Tone.blue;
    return Tone.slate;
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
      return AppColors.successFill;
    case 'held':
    case 'partially_refunded':
      return AppColors.info;
    case 'pending':
    case 'awaiting_verification':
    case 'reserved':
    case 'open':
    case 'not_submitted':
      return AppColors.warningFill;
    case 'overdue':
    case 'rejected':
    case 'expired':
    case 'maintenance':
      return AppColors.dangerFill;
    case 'checked_out':
    case 'occupied':
    case 'billed':
    case 'in_progress':
    case 'checked_in':
      return AppColors.info;
    case 'closed':
      return AppColors.text3;
    default:
      return AppColors.text3;
  }
}
