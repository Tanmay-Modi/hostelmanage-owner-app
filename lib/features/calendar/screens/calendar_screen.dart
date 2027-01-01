import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/calendar_event.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../core/l10n/l10n.dart';

final _calendarViewProvider = StateProvider.autoDispose<String>((ref) => 'week');

class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  IconData _iconFor(String type) {
    switch (type) {
      case 'move_in':
        return Icons.login_outlined;
      case 'move_out':
        return Icons.logout_outlined;
      case 'booking':
        return Icons.event_available_outlined;
      case 'payment':
        return Icons.payments_outlined;
      default:
        return Icons.event_note_outlined;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(_calendarViewProvider);
    final eventsAsync = ref.watch(calendarEventsProvider(view));

    return Scaffold(
      appBar: AppBar(
        title: Text(tr('Calendar')),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'today', label: Text(tr('Today'))),
                ButtonSegment(value: 'week', label: Text(tr('This Week'))),
              ],
              selected: {view},
              onSelectionChanged: (s) => ref.read(_calendarViewProvider.notifier).state = s.first,
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(calendarEventsProvider(view).future),
        child: AsyncListView<CalendarEvent>(
          asyncValue: eventsAsync,
          emptyIcon: Icons.event_note_outlined,
          emptyMessage: tr('No events in this period.'),
          separator: false,
          itemBuilder: (context, event) => AppListCard(
            leading: AppListIcon(icon: _iconFor(event.type)),
            title: event.label,
            subtitle: [if (event.sublabel != null) event.sublabel!, event.date].join(' · '),
            trailing: Text(event.status, style: const TextStyle(fontSize: 12)),
          ),
        ),
      ),
    );
  }
}
