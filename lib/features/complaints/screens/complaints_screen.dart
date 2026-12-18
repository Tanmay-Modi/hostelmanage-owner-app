import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../shared/ui/ui.dart';
import '../widgets/complaint_ui.dart';

/// Prototype `SCREENS.complaints`.
class ComplaintsScreen extends ConsumerStatefulWidget {
  const ComplaintsScreen({super.key});

  @override
  ConsumerState<ComplaintsScreen> createState() => _ComplaintsScreenState();
}

class _ComplaintsScreenState extends ConsumerState<ComplaintsScreen> {
  String _f = 'active';

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(complaintsProvider);
    final all = [...?async.valueOrNull]..sort((a, b) {
        final ra = complaintIsActive(a) ? 0 : 1, rb = complaintIsActive(b) ? 0 : 1;
        if (ra != rb) return ra - rb;
        return (parseDate(b.createdAt) ?? DateTime(0)).compareTo(parseDate(a.createdAt) ?? DateTime(0));
      });
    int n(bool Function(String s) t) => all.where((x) => t(x.status)).length;
    bool resolved(String s) => s == 'resolved' || s == 'closed';
    final list = switch (_f) {
      'active' => all.where(complaintIsActive).toList(),
      'open' => all.where((x) => x.status == 'open').toList(),
      'progress' => all.where((x) => x.status == 'in_progress').toList(),
      'resolved' => all.where((x) => resolved(x.status)).toList(),
      _ => all,
    };
    final active = n((s) => s == 'open' || s == 'in_progress');

    Widget body;
    if (async.isLoading && !async.hasValue) {
      body = const SkeletonList(rows: 5, header: false);
    } else if (async.hasError && !async.hasValue) {
      body = ErrorCard(what: 'complaints', onRetry: () => ref.invalidate(complaintsProvider));
    } else if (list.isEmpty) {
      body = const EmptyCard(kind: 'ok', title: 'No complaints', message: 'Nothing to fix right now — nice!');
    } else {
      body = HmList(children: [for (final x in list) ComplaintRow(complaint: x)]);
    }

    return HmScreen(
      title: 'Complaints',
      subtitle: async.hasValue ? Text('$active open') : null,
      onRefresh: () => ref.refresh(complaintsProvider.future),
      children: [
        HmChips<String>(
          value: _f,
          onChanged: (v) => setState(() => _f = v),
          options: [
            ('active', 'Active', active),
            ('open', 'Pending', n((s) => s == 'open')),
            ('progress', 'In progress', n((s) => s == 'in_progress')),
            ('resolved', 'Resolved', n(resolved)),
            ('all', 'All', all.length),
          ],
        ),
        const SizedBox(height: 12),
        body,
      ],
    );
  }
}
