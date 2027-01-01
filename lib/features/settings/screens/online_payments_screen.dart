import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/online_payment_settings.dart';
import '../../../shared/ui/ui.dart';
import '../widgets/payout_form.dart';
import '../../../core/l10n/l10n.dart';

/// The owner's payout details, given once for all their hostels, and whether
/// tenants of this hostel can pay online. The same as Settings, Online Payments on the website.
class OnlinePaymentsScreen extends ConsumerStatefulWidget {
  const OnlinePaymentsScreen({super.key});

  @override
  ConsumerState<OnlinePaymentsScreen> createState() => _OnlinePaymentsScreenState();
}

class _OnlinePaymentsScreenState extends ConsumerState<OnlinePaymentsScreen> {
  PayoutFormData? _form;

  /// The owner wants another bank account for this hostel only.
  bool _another = false;
  bool _busy = false;
  String? _err;

  @override
  void dispose() {
    _form?.dispose();
    super.dispose();
  }

  /// Runs [save] once at a time and shows the new state, also after a problem.
  Future<void> _do(Future<OnlinePaymentSettings> Function() save, String Function(OnlinePaymentSettings) done) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      final now = await save();
      if (!mounted) return;
      _another = false;
      showToast(context, done(now));
    } catch (e) {
      if (!mounted) return;
      if (e is ApiException) _form?.markErrors(e.fieldErrors);
      setState(() => _err = friendlyError(e));
    } finally {
      ref.invalidate(onlinePaymentSettingsProvider);
      if (mounted) setState(() => _busy = false);
    }
  }

  void _connect(PayoutFormData form) {
    FocusScope.of(context).unfocus();
    final err = form.validate();
    setState(() => _err = err);
    if (err != null) return;
    _do(
      () => ref.read(settingsRepositoryProvider).connectBank(form.toJson(), onlyThisHostel: form.onlyThisHostel),
      (s) => s.connected && s.ownWaiting == null ? tr('Your bank account is connected') : tr('Sent to Razorpay. Check back here for the result.'),
    );
  }

  /// The form for the main account, or for this hostel only.
  PayoutFormData _formFor(OnlinePaymentSettings s) {
    if (_form?.onlyThisHostel != _another) {
      _form?.dispose();
      _form = PayoutFormData(s.suggested, onlyThisHostel: _another);
    }
    return _form!;
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(onlinePaymentSettingsProvider);
    final s = async.valueOrNull;
    final form = s == null || !s.available || (s.connected && !_another) ? null : _formFor(s);
    return HmScreen(
      title: tr('Online payments'),
      hideTabBar: true,
      backLabel: tr('Settings'),
      onRefresh: () => ref.refresh(onlinePaymentSettingsProvider.future),
      sticky: form == null
          ? null
          : HmButton(label: tr('Connect bank account'), block: true, loading: _busy, loadingLabel: tr('Please wait…'), onTap: _busy ? null : () => _connect(form)),
      children: [
        if (s == null)
          async.hasError ? ErrorCard(what: 'online payments', onRetry: () => ref.invalidate(onlinePaymentSettingsProvider)) : const SkeletonList()
        else ...[
          if (!s.available)
            _Note(tr('Razorpay is not set up on this platform yet.'), Tone.red)
          else if (s.testMode)
            _Note(tr('Test mode: no real money moves. Tenants can try a payment before your bank account is connected.'), Tone.amber),
          HmList(children: [
            ToggleRow(
              icon: 'globe',
              tone: Tone.green,
              title: tr('Tenants of this hostel can pay online'),
              subtitle: tr('A bill paid online is marked as paid by itself'),
              value: s.enabled,
              onChanged: (v) => _do(
                () => ref.read(settingsRepositoryProvider).switchOnlinePayments(enabled: v),
                (now) => now.enabled ? tr('Online payments are on') : tr('Online payments are off'),
              ),
            ),
          ]),
          if (s.enabled && !s.connected && !s.testMode) FieldHint(tr('Tenants see the button once your payout details below are connected.')),
          FieldHint(
            tr('From each online payment Razorpay takes its fee{0}, and the rest goes to your bank, usually within 2 working days.', [s.commissionPercent > 0 ? tr(', {0} takes {1}%', [s.platformName, s.commissionPercent.toString().replaceFirst(RegExp(r'\.0$'), '')]) : '']),
          ),
          GroupLabel(tr('Payout details')),
          HmCard(
            child: KvList([
              (tr('Status'), tr(s.statusLabel)),
              if (s.bankLastDigits != null) (tr('Account ending in'), s.bankLastDigits!),
              if (s.connected) (tr('Used for'), s.onlyThisHostel ? tr('Only this hostel') : tr('All your hostels')),
              if (s.ownWaiting != null) (tr('Another account for this hostel'), s.ownWaiting!.label),
            ]),
          ),
          if (s.statusNote?.isNotEmpty ?? false) _Note(s.statusNote!, Tone.amber),
          if (s.ownWaiting?.note?.isNotEmpty ?? false) _Note(s.ownWaiting!.note!, Tone.amber),
          if (s.ownWaiting != null) FieldHint(tr('Until that account is connected, the money goes to your main account.')),
          if (s.canCheckStatus) ...[
            const SizedBox(height: 10),
            HmButton(
              label: tr('Check status now'),
              kind: BtnKind.soft,
              block: true,
              onTap: _busy ? null : () => _do(ref.read(settingsRepositoryProvider).refreshBankStatus, (now) => tr('Status: {0}', [tr(now.ownWaiting?.label ?? now.statusLabel)])),
            ),
          ],
          if (s.connected) ...[
            FieldHint(tr('To change this bank account, contact support. Changing it in Bank details does not change it at Razorpay.')),
            if (s.hostelCount > 1) ...[
              const SizedBox(height: 10),
              if (s.onlyThisHostel || s.ownWaiting != null)
                HmButton(
                  label: tr('Use my main account for this hostel'),
                  kind: BtnKind.ghost,
                  block: true,
                  onTap: _busy ? null : () => _do(ref.read(settingsRepositoryProvider).useMainBank, (_) => tr('This hostel uses your main account')),
                ),
              if (!s.onlyThisHostel)
                HmButton(
                  label: _another ? tr('Cancel') : tr('Use another account for this hostel'),
                  kind: BtnKind.ghost,
                  block: true,
                  onTap: _busy
                      ? null
                      : () => setState(() {
                            _another = !_another;
                            _err = null;
                          }),
                ),
            ],
          ] else if (s.available)
            FieldHint(tr('Fill this in once. It connects {0}, and every hostel you add later. You don\'t need to sign up at Razorpay.', [s.hostelCount > 1 ? tr('all your hostels') : tr('your hostel')])),
          if (form != null) PayoutFormFields(data: form, businessTypes: s.businessTypes, onChanged: () => setState(() => _err = null)),
          if (_err != null) Padding(padding: const EdgeInsets.only(top: 10), child: FieldError(_err!)),
        ],
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text, this.tone);
  final String text;
  final Tone tone;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: tone.bg(context.c), borderRadius: BorderRadius.circular(16)),
        child: Text(text, style: hmText(13.5, w: 500, color: tone.fg(context.c))),
      );
}
