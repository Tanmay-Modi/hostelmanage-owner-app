import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/repositories/gate_pass_scan_source.dart';
import '../../../data/models/gate_pass_scan_result.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_toast.dart';

class GatePassScanResultScreen extends ConsumerStatefulWidget {
  const GatePassScanResultScreen({super.key, required this.qrToken, required this.source});

  final String qrToken;
  final GatePassScanSource source;

  @override
  ConsumerState<GatePassScanResultScreen> createState() => _GatePassScanResultScreenState();
}

class _GatePassScanResultScreenState extends ConsumerState<GatePassScanResultScreen> {
  late Future<GatePassScanResult> _future;
  bool _acting = false;

  @override
  void initState() {
    super.initState();
    _future = widget.source.scan(widget.qrToken);
  }

  Future<void> _checkOut(GatePassScanResult pass) async {
    setState(() => _acting = true);
    try {
      final updated = await widget.source.checkOut(pass.id);
      if (!mounted) return;
      setState(() => _future = Future.value(updated));
      AppToast.show(context, 'Checked out successfully.', kind: ToastKind.success);
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(context, e.displayMessage, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _acting = false);
    }
  }

  Future<void> _checkIn(GatePassScanResult pass) async {
    setState(() => _acting = true);
    try {
      final updated = await widget.source.checkIn(pass.id);
      if (!mounted) return;
      setState(() => _future = Future.value(updated));
      AppToast.show(context, 'Checked in successfully.', kind: ToastKind.success);
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(context, e.displayMessage, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _acting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gate Pass')),
      body: FutureBuilder<GatePassScanResult>(
        future: _future,
        builder: (context, snapshot) {
          final colors = context.colors;
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            final message = snapshot.error is ApiException ? (snapshot.error as ApiException).displayMessage : 'Something went wrong.';
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.circle_x, size: 72, color: colors.danger),
                    const SizedBox(height: 16),
                    const Text('Invalid QR Code', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text(message, textAlign: TextAlign.center, style: TextStyle(color: colors.textSecondary)),
                    const SizedBox(height: 24),
                    ElevatedButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Scan Another')),
                  ],
                ),
              ),
            );
          }

          final pass = snapshot.data!;
          final statusColor = switch (pass.status) {
            'approved' => colors.info,
            'checked_out' => colors.warning,
            'returned' => colors.success,
            _ => colors.danger,
          };

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  border: Border.all(color: statusColor, width: 1.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(LucideIcons.shield_check, color: statusColor),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(pass.statusLabel, style: TextStyle(fontWeight: FontWeight.w700, color: statusColor)),
                          Text(pass.statusMessage, style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(pass.tenantName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              Text('Room ${pass.roomNumber}', style: TextStyle(color: colors.textSecondary)),
              const SizedBox(height: 16),
              _row('Type', pass.typeLabel, colors.textSecondary),
              if (pass.reason != null && pass.reason!.isNotEmpty) _row('Reason', pass.reason!, colors.textSecondary),
              if (pass.phoneNumber != null) _row('Phone', pass.phoneNumber!, colors.textSecondary),
              _row('Exit', '${pass.exitDate} ${pass.exitTime}', colors.textSecondary),
              _row('Expected return', '${pass.expectedReturnDate} ${pass.expectedReturnTime}', colors.textSecondary),
              if (pass.actualExitAt != null) _row('Actual exit', pass.actualExitAt!, colors.textSecondary),
              if (pass.actualReturnAt != null) _row('Actual return', pass.actualReturnAt!, colors.textSecondary),
              const SizedBox(height: 28),
              if (pass.canCheckOut)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(LucideIcons.log_out),
                    label: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: _acting ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Check Out'),
                    ),
                    onPressed: _acting ? null : () => _checkOut(pass),
                  ),
                )
              else if (pass.canCheckIn)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(LucideIcons.log_in),
                    label: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: _acting ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Check In'),
                    ),
                    onPressed: _acting ? null : () => _checkIn(pass),
                  ),
                )
              else
                Center(
                  child: Text(
                    'No action available for this pass right now.',
                    style: TextStyle(color: colors.textSecondary),
                  ),
                ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Scan Another')),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _row(String label, String value, Color labelColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 120, child: Text(label, style: TextStyle(color: labelColor, fontSize: 13))),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}
