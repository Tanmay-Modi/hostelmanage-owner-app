import 'package:flutter/material.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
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
      return Colors.green;
    case 'pending':
    case 'awaiting_verification':
    case 'reserved':
    case 'open':
    case 'not_submitted':
      return Colors.orange;
    case 'overdue':
    case 'rejected':
    case 'expired':
    case 'maintenance':
      return Colors.red;
    case 'checked_out':
    case 'occupied':
    case 'in_progress':
    case 'checked_in':
      return Colors.blue;
    case 'closed':
      return Colors.grey;
    default:
      return Colors.grey;
  }
}
