import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/staff_providers.dart';
import 'qr_scanner_screen.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';

/// Landing screen for a signed-in Staff member (whatever their actual role —
/// caretaker, cook, security, etc.; see Staff::getRole()). Only gate-pass
/// scanning exists so far, so this is deliberately minimal — it never shows
/// anything else from the owner's dashboard (tenant/financial data).
class StaffHomeScreen extends ConsumerWidget {
  const StaffHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(staffSessionControllerProvider);
    final staff = state.session;
    final colors = context.colors;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Staff'),
        actions: [
          IconButton(
            icon: Icon(LucideIcons.log_out, color: colors.danger),
            tooltip: 'Sign out',
            onPressed: () => ref.read(staffSessionControllerProvider.notifier).logout(),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(LucideIcons.scan_line, size: 96, color: Colors.indigo),
              const SizedBox(height: 16),
              if (staff != null) ...[
                Text('Signed in as ${staff.fullName}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(staff.role, style: TextStyle(color: colors.textSecondary)),
                const SizedBox(height: 32),
              ],
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(LucideIcons.scan_line),
                  label: const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Text('Scan Gate Pass', style: TextStyle(fontSize: 16))),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => QrScannerScreen(source: ref.read(gatePassScanRepositoryProvider))),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
