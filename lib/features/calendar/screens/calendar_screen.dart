import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/calendar_event.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/empty_state.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

final _calendarViewProvider = StateProvider.autoDispose<String>((ref) => 'week');

class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  IconData _iconFor(String type) {
    switch (type) {
      case 'move_in':
        return LucideIcons.log_in;
      case 'move_out':
        return LucideIcons.log_out;
      case 'booking':
        return LucideIcons.calendar_check;
      case 'payment':
        return LucideIcons.wallet;
      default:
        return LucideIcons.calendar_days;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(_calendarViewProvider);
    final eventsAsync = ref.watch(calendarEventsProvider(view));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'today', label: Text('Today')),
                ButtonSegment(value: 'week', label: Text('This Week')),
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
          emptyIcon: LucideIcons.calendar_days,
          emptyMessage: 'No events in this period.',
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
