import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/routes.dart';
import '../../../core/providers/auth_providers.dart';
import '../../../shared/ui/ui.dart';
import '../../shell/screens/owner_shell.dart';
import '../../../core/l10n/l10n.dart';

/// Shown for a moment while the app changes to another hostel. By the time it
/// leaves, the old screens are gone and with them everything they had loaded,
/// so the new hostel never starts with the old one's rooms or payments.
class OpeningHostelScreen extends ConsumerStatefulWidget {
  const OpeningHostelScreen({super.key});

  @override
  ConsumerState<OpeningHostelScreen> createState() => _OpeningHostelScreenState();
}

class _OpeningHostelScreenState extends ConsumerState<OpeningHostelScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  Future<void> _open() async {
    final shown = Future<void>.delayed(AppFade.duration + const Duration(milliseconds: 330));
    final session = ref.read(sessionControllerProvider.notifier);
    var allowed = true;
    try {
      allowed = session.checkHostelAccess(await ref.read(selectedPropertyProvider.future));
    } catch (_) {
      // No connection: the hostel's own screens say so and offer a retry.
    }
    await shown;
    if (!mounted) return;
    HmShell.go(HmShell.home);
    if (!allowed) session.markSubscriptionBlockShown();
    Navigator.of(context).pushNamedAndRemoveUntil(allowed ? AppRoutes.shell : AppRoutes.subscriptionBlocked, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final hostel = ref.watch(selectedPropertyProvider).valueOrNull;
    return Scaffold(
      backgroundColor: c.bg,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const HmTile(icon: 'building', tone: Tone.indigo, size: 72, iconSize: 30),
            const SizedBox(height: 18),
            Text(tr('Opening'), style: T.small(context, color: c.text2)),
            const SizedBox(height: 2),
            Text(hostel?.name ?? tr('your hostel'), textAlign: TextAlign.center, style: hmText(22, w: 750, ls: -.02, color: c.text)),
          ]),
        ),
      ),
    );
  }
}
