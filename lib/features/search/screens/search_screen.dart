import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/search_result.dart';
import '../../beds/screens/bed_detail_screen.dart';
import '../../bookings/screens/booking_requests_screen.dart';
import '../../complaints/screens/complaint_detail_screen.dart';
import '../../floors/screens/floors_screen.dart';
import '../../notices/screens/notices_screen.dart';
import '../../payments/screens/payments_screen.dart';
import '../../rooms/screens/room_detail_screen.dart';
import '../../tenants/screens/tenant_detail_screen.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';

const _categoryIcons = {
  'Tenants': LucideIcons.user,
  'Floors': LucideIcons.layers,
  'Rooms': LucideIcons.door_closed,
  'Beds': LucideIcons.bed,
  'Bookings': LucideIcons.calendar_check,
  'Complaints': LucideIcons.triangle_exclamation_point,
  'Notices': LucideIcons.megaphone,
  'Payments': LucideIcons.wallet,
};

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  List<SearchGroup> _groups = [];
  bool _loading = false;
  String _lastQuery = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () => _search(value.trim()));
  }

  Future<void> _search(String query) async {
    if (query == _lastQuery) return;
    _lastQuery = query;

    if (query.length < 2) {
      setState(() => _groups = []);
      return;
    }

    setState(() => _loading = true);
    try {
      final groups = await ref.read(searchRepositoryProvider).search(query);
      if (!mounted || query != _lastQuery) return;
      setState(() => _groups = groups);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openItem(BuildContext context, String category, SearchItem item) {
    final Widget screen = switch (category) {
      'Tenants' => TenantDetailScreen(tenantId: item.id),
      'Rooms' => RoomDetailScreen(roomId: item.id),
      'Beds' => BedDetailScreen(bedId: item.id),
      'Complaints' => ComplaintDetailScreen(complaintId: item.id),
      'Floors' => const FloorsScreen(),
      'Bookings' => const BookingRequestsScreen(),
      'Notices' => const NoticesScreen(),
      'Payments' => const PaymentsScreen(),
      _ => const SizedBox.shrink(),
    };
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          onChanged: _onChanged,
          decoration: const InputDecoration(
            hintText: 'Search tenants, rooms, bookings...',
            border: InputBorder.none,
          ),
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          if (_controller.text.isNotEmpty)
            IconButton(
              icon: const Icon(LucideIcons.x),
              onPressed: () {
                _controller.clear();
                _onChanged('');
              },
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _groups.isEmpty
              ? Center(
                  child: Text(
                    _lastQuery.length < 2 ? 'Type at least 2 characters to search' : 'No results for "$_lastQuery"',
                    style: TextStyle(color: context.colors.textSecondary),
                  ),
                )
              : ListView(
                  children: [
                    for (final group in _groups) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                        child: Text(
                          group.category,
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(color: context.colors.textSecondary, fontWeight: FontWeight.w700),
                        ),
                      ),
                      for (final item in group.items)
                        ListTile(
                          leading: Icon(_categoryIcons[group.category] ?? LucideIcons.search),
                          title: Text(item.label),
                          subtitle: item.sublabel != null ? Text(item.sublabel!) : null,
                          onTap: () => _openItem(context, group.category, item),
                        ),
                    ],
                  ],
                ),
    );
  }
}
