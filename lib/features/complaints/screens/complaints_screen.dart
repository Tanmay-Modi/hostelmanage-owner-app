import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/complaint.dart';
import '../../../core/providers/data_providers.dart';
import '../../../shared/ui/ui.dart';
import '../widgets/complaint_ui.dart';
import '../../../core/l10n/l10n.dart';

/// Prototype `SCREENS.complaints`.
class ComplaintsScreen extends ConsumerStatefulWidget {
  const ComplaintsScreen({super.key});

  @override
  ConsumerState<ComplaintsScreen> createState() => _ComplaintsScreenState();
}

class _ComplaintsScreenState extends ConsumerState<ComplaintsScreen> {
  String _f = 'active';
  bool _loadingMore = false;

  void _reload() {
    ref.invalidate(complaintsProvider);
    ref.invalidate(closedComplaintsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final openAsync = ref.watch(complaintsProvider);
    final closedAsync = ref.watch(closedComplaintsProvider);
    final open = openAsync.valueOrNull ?? const <Complaint>[];
    final closed = [...?closedAsync.valueOrNull].where((x) => !x.isOpen).toList();
    final closedN = closedAsync.valueOrNull?.total;
    int n(String s) => open.where((x) => x.status == s).length;
    final list = switch (_f) {
      'active' => open,
      'open' => open.where((x) => x.status == 'open').toList(),
      'progress' => open.where((x) => x.status == 'in_progress').toList(),
      'resolved' => closed,
      _ => [...open, ...closed],
    };
    final withClosed = _f == 'resolved' || _f == 'all';
    final async = _f == 'resolved' ? closedAsync : openAsync;
    final active = open.length;

    Widget body;
    if (async.isLoading && !async.hasValue) {
      body = const SkeletonList(rows: 5, header: false);
    } else if (async.hasError && !async.hasValue) {
      body = ErrorCard(what: 'complaints', onRetry: _reload);
    } else if (list.isEmpty) {
      body = EmptyCard(kind: 'ok', title: tr('No complaints'), message: tr('Nothing to fix right now — nice!'));
    } else {
      body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        HmList(children: [for (final x in list) ComplaintRow(complaint: x)]),
        if (withClosed && closedAsync.valueOrNull?.nextPage != null) ...[
          const SizedBox(height: 12),
          HmButton(
            label: tr('Load more'),
            kind: BtnKind.ghost,
            block: true,
            loading: _loadingMore,
            onTap: () async {
              setState(() => _loadingMore = true);
              await runGuarded(context, () => ref.read(closedComplaintsProvider.notifier).loadMore());
              if (mounted) setState(() => _loadingMore = false);
            },
          ),
        ],
      ]);
    }

    return HmScreen(
      title: tr('Complaints'),
      subtitle: openAsync.hasValue ? Text(tr('{0} open', [active])) : null,
      onRefresh: () async {
        _reload();
        await ref.read(complaintsProvider.future);
      },
      children: [
        HmChips<String>(
          value: _f,
          onChanged: (v) => setState(() => _f = v),
          options: [
            ('active', tr('Active'), active),
            ('open', tr('Pending'), n('open')),
            ('progress', tr('In progress'), n('in_progress')),
            ('resolved', tr('Resolved'), closedN),
            ('all', tr('All'), closedN == null ? null : active + closedN),
          ],
        ),
        const SizedBox(height: 12),
        body,
      ],
    );
  }
}
