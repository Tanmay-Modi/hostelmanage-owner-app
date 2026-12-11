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
      return Colors.green;
    case 'pending':
    case 'awaiting_verification':
    case 'reserved':
      return Colors.orange;
    case 'overdue':
    case 'rejected':
    case 'expired':
    case 'maintenance':
      return Colors.red;
    case 'checked_out':
    case 'occupied':
      return Colors.blue;
    default:
      return Colors.grey;
  }
}
