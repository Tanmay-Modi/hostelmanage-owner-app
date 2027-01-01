import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/complaint.dart';
import '../../../shared/ui/ui.dart';
import '../screens/complaint_detail_screen.dart';
import '../../../core/l10n/l10n.dart';

/// `CAT_IC` — icon by complaint category.
String complaintIcon(String category) {
  final k = category.toLowerCase();
  if (k.contains('electric')) return 'zap';
  if (k.contains('plumb') || k.contains('water')) return 'wrench';
  if (k.contains('internet') || k.contains('wifi') || k.contains('wi-fi')) return 'globe';
  if (k.contains('furniture') || k.contains('bed')) return 'bed';
  if (k.contains('food') || k.contains('mess')) return 'food';
  if (k.contains('clean') || k.contains('housekeep')) return 'sparkle';
  return 'wrench';
}

/// Tile tone. The backend has no priority, so the tone follows status.
Tone complaintTone(String status) => switch (status) {
      'open' => Tone.amber,
      'in_progress' => Tone.blue,
      'resolved' || 'closed' => Tone.green,
      _ => Tone.slate,
    };

bool complaintIsActive(Complaint c) => c.isOpen;

Future<void> openComplaint(BuildContext context, WidgetRef ref, Complaint c) async {
  final providers = context.providers;
  await hmPush(context, ComplaintDetailScreen(complaintId: c.id));
  providers.invalidate(complaintsProvider);
}

/// `cmpRow()`.
class ComplaintRow extends ConsumerWidget {
  const ComplaintRow({super.key, required this.complaint});
  final Complaint complaint;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = complaint;
    final created = parseDate(c.createdAt);
    return HmListItem(
      alignTop: true,
      leading: HmTile(icon: complaintIcon(c.category), tone: complaintTone(c.status), iconSize: 19),
      titleWidget: Row(children: [
        Expanded(child: Text(c.subject, maxLines: 1, overflow: TextOverflow.ellipsis, style: T.liTitle(context))),
        const SizedBox(width: 8),
        StatusBadge(c.status, label: c.statusLabel.isEmpty ? null : tr(c.statusLabel)),
      ]),
      subtitle: [c.tenantName, c.category, if (created != null) ago(created)].where((s) => s.isNotEmpty).join(' · '),
      onTap: () => openComplaint(context, ref, c),
    );
  }
}
