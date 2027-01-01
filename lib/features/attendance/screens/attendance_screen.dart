import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/attendance_record.dart';
import '../../../data/models/attendance_summary.dart';
import '../../../data/models/staff.dart';
import '../../../shared/ui/ui.dart';
import '../../payments/widgets/money_sheets.dart' show isoDay;
import '../../../core/l10n/l10n.dart';

/// How the owner can mark a day. Leave comes from approved leave requests.
Map<String, String> get attendanceStatuses => {'present': tr('Present'), 'absent': tr('Absent'), 'late': tr('Late'), 'half_day': tr('Half day')};

Tone _tone(String status) => switch (status) {
      'present' => Tone.green,
      'absent' => Tone.red,
      'late' || 'half_day' => Tone.amber,
      _ => Tone.slate,
    };

String _label(String status) => attendanceStatuses[status] ?? (status.isEmpty ? '—' : status[0].toUpperCase() + status.substring(1).replaceAll('_', ' '));

/// One day of all staff, to mark and to correct, with this month's totals.
class AttendanceScreen extends ConsumerStatefulWidget {
  const AttendanceScreen({super.key});

  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  DateTime _day = DateUtils.dateOnly(DateTime.now());
  String? _busyStaffId;

  String get _iso => isoDay(_day);
  bool get _isToday => DateUtils.isSameDay(_day, DateTime.now());

  void _shift(int days) {
    final next = DateUtils.addDaysToDate(_day, days);
    if (!next.isAfter(DateTime.now())) setState(() => _day = next);
  }

  Future<void> _pick() async {
    final picked = await showDatePicker(context: context, initialDate: _day, firstDate: DateTime(2020), lastDate: DateTime.now());
    if (picked != null && mounted) setState(() => _day = DateUtils.dateOnly(picked));
  }

  Future<void> _mark(Staff staff, AttendanceRecord? record) async {
    final providers = context.providers;
    final iso = _iso;
    final choice = await showHmSheet<String>(
      context,
      title: '${staff.fullName} · ${dfmt(_day)}',
      builder: (ctx) => HmList(inSheet: true, children: [
        for (final e in attendanceStatuses.entries)
          HmListItem(
            compact: true,
            title: e.value,
            trailing: record?.status == e.key ? HmIcon('check', size: 18, sw: 2.4, color: ctx.c.primary) : null,
            onTap: () => Navigator.of(ctx).pop(e.key),
          ),
      ]),
    );
    if (choice == null || choice == record?.status || !mounted) return;
    setState(() => _busyStaffId = staff.id);
    final repo = providers.read(attendanceRepositoryProvider);
    await runGuarded(
      context,
      () => record == null ? repo.mark(staffId: staff.id, date: iso, status: choice) : repo.correct(record.id, status: choice),
      success: '${staff.fullName}: ${attendanceStatuses[choice]}',
    );
    // Also when it failed: someone else may have marked it meanwhile.
    providers.invalidate(attendanceDayProvider(iso));
    providers.invalidate(attendanceSummaryProvider);
    if (mounted) setState(() => _busyStaffId = null);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final staff = ref.watch(staffProvider);
    final day = ref.watch(attendanceDayProvider(_iso));
    final summary = ref.watch(attendanceSummaryProvider).valueOrNull ?? const <AttendanceSummaryRow>[];
    final records = {for (final r in day.valueOrNull ?? const <AttendanceRecord>[]) r.staffId: r};
    // Someone who left stays visible on the days they worked.
    final list = (staff.valueOrNull ?? const <Staff>[]).where((s) => s.status == 'active' || records.containsKey(s.id)).toList();

    Widget body;
    if ((staff.hasError && !staff.hasValue) || (day.hasError && !day.hasValue)) {
      body = ErrorCard(what: 'attendance', onRetry: () {
        ref.invalidate(staffProvider);
        ref.invalidate(attendanceDayProvider(_iso));
      });
    } else if (!staff.hasValue || !day.hasValue) {
      body = const SkeletonList(rows: 4, header: false);
    } else if (list.isEmpty) {
      body = EmptyCard(kind: 'users', title: tr('No staff added'), message: tr('Add your staff first, then mark their attendance here.'));
    } else {
      body = HmList(children: [
        for (final s in list)
          HmListItem(
            leading: HmAvatar(name: s.fullName),
            title: s.fullName,
            subtitle: (records[s.id]?.notes ?? '').isEmpty ? s.role : '${s.role} · ${records[s.id]!.notes}',
            trailing: _busyStaffId == s.id
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : records[s.id] == null
                    ? Text(tr('Mark'), style: hmText(14, w: 600, color: c.primary))
                    : HmBadge(_label(records[s.id]!.status), tone: _tone(records[s.id]!.status)),
            onTap: _busyStaffId != null ? null : () => _mark(s, records[s.id]),
          ),
      ]);
    }

    return HmScreen(
      title: tr('Attendance'),
      hideTabBar: true,
      onRefresh: () async {
        ref.invalidate(staffProvider);
        ref.invalidate(attendanceSummaryProvider);
        ref.invalidate(attendanceDayProvider(_iso));
        await ref.read(attendanceDayProvider(_iso).future);
      },
      children: [
        Row(children: [
          HmIconButton(icon: 'left', filled: true, semanticLabel: tr('Previous day'), onTap: () => _shift(-1)),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _pick,
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                alignment: Alignment.center,
                child: Text(_isToday ? tr('Today · {0}', [dfmt(_day)]) : dfmt(_day), style: hmText(15, w: 700, color: c.text)),
              ),
            ),
          ),
          Opacity(
            opacity: _isToday ? .35 : 1,
            child: HmIconButton(icon: 'right', filled: true, semanticLabel: tr('Next day'), onTap: _isToday ? null : () => _shift(1)),
          ),
        ]),
        const SizedBox(height: 12),
        body,
        if (list.isNotEmpty) FieldHint(tr('Tap a name to mark or correct the day.')),
        if (summary.isNotEmpty) ...[
          GroupLabel(tr('This month')),
          HmList(children: [
            for (final row in summary)
              HmListItem(
                compact: true,
                title: row.staffName,
                subtitle: tr('Present {0} · Absent {1} · Late {2} · Leave {3}', [row.present, row.absent, row.late, row.leave]),
              ),
          ]),
        ],
      ],
    );
  }
}
