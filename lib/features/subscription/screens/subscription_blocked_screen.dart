import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/routes.dart';
import '../../../core/network/api_config.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/auth_providers.dart';
import '../../../data/models/property.dart';
import '../../../shared/ui/ui.dart';
import '../../hostels/widgets/hostel_switcher.dart';
import 'subscription_screen.dart';
import '../../../core/l10n/l10n.dart';

/// Shown when the backend refuses `/api/pg/*` with a 402 — the hostel's
/// trial or subscription has lapsed, been suspended, its plan was retired,
/// or the hostel was deactivated (`RequirePgApiSubscriptionSubscriber`).
///
/// The app has no checkout, so renewing happens on the website; this screen
/// explains why, links there, and lets the owner check again afterwards.
class SubscriptionBlockedScreen extends ConsumerStatefulWidget {
  const SubscriptionBlockedScreen({super.key});

  @override
  ConsumerState<SubscriptionBlockedScreen> createState() => _SubscriptionBlockedScreenState();
}

class _SubscriptionBlockedScreenState extends ConsumerState<SubscriptionBlockedScreen> {
  bool _checking = false;

  /// Codes where paying again can't help — only the Hostel Manage team can.
  static const _contactSupportCodes = {'HOSTEL_DEACTIVATED', 'SUBSCRIPTION_SUSPENDED', 'RENEWAL_REQUIRED'};

  Future<void> _checkAgain() async {
    setState(() => _checking = true);
    final session = ref.read(sessionControllerProvider.notifier);
    try {
      ref.invalidate(myPropertiesProvider);
      final hostel = await ref.read(selectedPropertyProvider.future);
      final allowed = session.checkHostelAccess(hostel);
      if (!mounted) return;
      if (allowed) {
        Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.shell, (route) => false);
      } else {
        session.markSubscriptionBlockShown();
        showToast(context, tr('Your subscription is still not active.'), kind: ToastKind.warn);
      }
    } on ApiException catch (e) {
      // A 401 signs the owner out; anything else (offline, 5xx) is shown.
      if (mounted && !e.isAuthError) showToast(context, e.displayMessage, kind: ToastKind.error);
    } catch (_) {
      if (mounted) showToast(context, tr('Couldn’t reach the server.'), kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  void _openWebsite() {
    launchUrl(Uri.parse('${ApiConfig.baseUrl}/admin/login'), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionControllerProvider.notifier);
    final code = session.subscriptionBlockedCode;
    final message = session.subscriptionBlockedMessage ?? ApiException.fallbackFor(402);
    final contactSupport = _contactSupportCodes.contains(code);
    final current = ref.watch(selectedPropertyProvider).valueOrNull;
    final others = (ref.watch(myPropertiesProvider).valueOrNull ?? const <Property>[]).where((p) => p.id != current?.id).toList();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: const HmIcon('lock', size: 32, color: AppColors.primary),
              ),
              const SizedBox(height: 20),
              Text(
                contactSupport ? tr('Access paused') : tr('Subscription required'),
                textAlign: TextAlign.center,
                style: hmText(22, w: 750, ls: -.02),
              ),
              const SizedBox(height: 10),
              if (current != null && others.isNotEmpty) ...[
                Text(current.name, textAlign: TextAlign.center, style: hmText(15, w: 700)),
                const SizedBox(height: 4),
              ],
              Text(message, textAlign: TextAlign.center, style: hmText(15, color: const Color(0xFF6B5A4E))),
              const SizedBox(height: 8),
              Text(
                contactSupport
                    ? tr('Please contact the Hostel Manage team to restore access.')
                    : tr('Renew your plan on the Hostel Manage website, then tap “Check again”.'),
                textAlign: TextAlign.center,
                style: hmText(14, color: const Color(0xFF6B5A4E)),
              ),
              const SizedBox(height: 28),
              if (!contactSupport) ...[
                HmButton(label: tr('Renew on website'), icon: 'globe', block: true, onTap: _openWebsite),
                const SizedBox(height: 12),
              ],
              HmButton(
                label: tr('Check again'),
                icon: 'refresh',
                kind: contactSupport ? BtnKind.primary : BtnKind.soft,
                block: true,
                loading: _checking,
                onTap: _checking ? null : _checkAgain,
              ),
              const SizedBox(height: 12),
              HmButton(
                label: tr('View my plan'),
                icon: 'card',
                kind: BtnKind.ghost,
                block: true,
                onTap: () => hmPush(context, const SubscriptionScreen(), form: true),
              ),
              if (others.isNotEmpty) ...[
                const SizedBox(height: 12),
                HmButton(label: tr('Open another hostel'), icon: 'building', kind: BtnKind.ghost, block: true, onTap: () => showHostelSwitcher(context)),
              ],
              const SizedBox(height: 4),
              HmButton(
                label: tr('Log out'),
                icon: 'logout',
                kind: BtnKind.plain,
                block: true,
                onTap: () => ref.read(sessionControllerProvider.notifier).logout(),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
