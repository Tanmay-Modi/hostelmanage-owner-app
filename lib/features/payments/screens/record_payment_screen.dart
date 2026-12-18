import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../shared/ui/ui.dart';
import '../payment_math.dart';
import '../widgets/payment_ui.dart';

/// `A.recordPayment` form. Same `POST /pg/payments` fields and validation as
/// before (amount > 0, due date required); presentation follows the prototype.
class RecordPaymentScreen extends ConsumerStatefulWidget {
  const RecordPaymentScreen({super.key, required this.bookingId, required this.tenantName, this.suggestedAmount});

  final String bookingId;
  final String tenantName;
  final double? suggestedAmount;

  @override
  ConsumerState<RecordPaymentScreen> createState() => _RecordPaymentScreenState();
}

class _RecordPaymentScreenState extends ConsumerState<RecordPaymentScreen> {
  late final _amount = TextEditingController(text: widget.suggestedAmount?.toStringAsFixed(0) ?? '');
  String _dueDate = _iso(DateTime.now());
  DateTime _billing = thisMonth();
  final _transactionId = TextEditingController();
  final _notes = TextEditingController();
  String _paymentMethod = 'cash';
  bool _markPaidNow = true;
  bool _notifyWhatsapp = true;
  bool _saving = false;
  String? _amountErr;
  int _shake = 0;

  static String _iso(DateTime d) => d.toIso8601String().split('T').first;
  String get _billingPeriod => '${_billing.year}-${_billing.month.toString().padLeft(2, '0')}';

  @override
  void dispose() {
    _amount.dispose();
    _transactionId.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_dueDate) ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _dueDate = _iso(picked));
  }

  Future<void> _pickBilling() async {
    final v = await showHmSheet<DateTime>(
      context,
      title: 'Billing period',
      builder: (ctx) => HmList(inSheet: true, inset: 14, children: [
        for (var i = 1; i >= -11; i--)
          Builder(builder: (_) {
            final m = addMonths(thisMonth(), i);
            return HmCheckRow(
              radio: true,
              checked: m == _billing,
              onTap: () => Navigator.of(ctx).pop(m),
              child: Text('${kFullMonths[m.month - 1]} ${m.year}', style: hmText(15, w: 600, color: ctx.c.text)),
            );
          }),
      ]),
    );
    if (v != null && mounted) setState(() => _billing = v);
  }

  Future<void> _submit() async {
    final providers = context.providers;
    FocusScope.of(context).unfocus();
    final value = double.tryParse(_amount.text.trim());
    if (value == null || value <= 0) {
      setState(() {
        _amountErr = 'Enter the amount received';
        _shake++;
      });
      return;
    }
    setState(() {
      _amountErr = null;
      _saving = true;
    });
    final nav = Navigator.of(context);
    try {
      await ref.read(paymentRepositoryProvider).create(
            bookingId: widget.bookingId,
            amount: value,
            dueDate: _dueDate,
            paymentMethod: _paymentMethod,
            billingPeriod: _billingPeriod,
            paidAt: _markPaidNow ? _iso(DateTime.now()) : null,
            transactionId: _transactionId.text.trim().isEmpty ? null : _transactionId.text.trim(),
            notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
            notifyWhatsapp: _notifyWhatsapp && _markPaidNow,
          );
      providers.invalidate(paymentsProvider);
      if (!mounted) return;
      nav.pop(true);
      if (nav.mounted) {
        fire(showSuccessSheet(
          nav.context,
          title: _markPaidNow ? 'Payment recorded' : 'Due added',
          message: _markPaidNow
              ? '${inr(value)} from ${widget.tenantName} via ${methodLabel(_paymentMethod)} for ${kFullMonths[_billing.month - 1]}.'
              : '${inr(value)} is now due from ${widget.tenantName} on ${dstr(_dueDate)}.',
        ));
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      showToast(context, e.displayMessage, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final rent = widget.suggestedAmount;
    final quick = <double>{if (rent != null && rent > 0) rent, if (rent != null && rent > 0) (rent / 2).roundToDouble()}.toList();
    final isCash = _paymentMethod == 'cash';
    return HmScreen(
      title: 'Record payment',
      large: false,
      modal: true,
      hideTabBar: true,
      backLabel: 'Cancel',
      sticky: HmButton(label: 'Save payment', block: true, loading: _saving, loadingLabel: 'Saving…', onTap: _saving ? null : _submit),
      children: [
        const SizedBox(height: 4),
        HmCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(children: [
            HmAvatar(name: widget.tenantName, size: 34),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.tenantName, style: T.liTitle(context), maxLines: 1, overflow: TextOverflow.ellipsis),
                if (rent != null) Text('Monthly rent ${inr(rent)}', style: T.liSub(context)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        Shake(
          trigger: _shake,
          child: Column(children: [
            Text('Amount received', style: hmText(12, w: 600, color: c.text2)),
            Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
              Text('₹', style: hmText(28, w: 700, color: c.text2)),
              SizedBox(
                width: 200,
                child: TextField(
                  controller: _amount,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                  textAlign: TextAlign.center,
                  onChanged: (_) {
                    if (_amountErr != null) setState(() => _amountErr = null);
                  },
                  style: hmText(36, w: 780, ls: -.02, color: c.text, tabular: true),
                  cursorColor: c.primary,
                  decoration: hmBare(InputDecoration(
                    isCollapsed: true,
                    contentPadding: const EdgeInsets.fromLTRB(0, 4, 0, 6),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    hintText: '0',
                    hintStyle: hmText(36, w: 780, ls: -.02, color: c.text3, tabular: true),
                  )),
                ),
              ),
            ]),
            if (_amountErr != null) FieldError(_amountErr!),
          ]),
        ),
        if (quick.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(alignment: WrapAlignment.center, spacing: 6, children: [
            for (final v in quick) HmChip(label: inr(v), onTap: () => setState(() {
                  _amount.text = v.toStringAsFixed(0);
                  _amountErr = null;
                })),
          ]),
        ],
        GroupLabel('Payment method', margin: const EdgeInsets.fromLTRB(4, 18, 4, 8)),
        Grid(columns: 4, gap: 8, children: [
          for (final e in kPaymentMethods.entries) _MethodOption(icon: methodIcon(e.key), label: e.value.replaceAll(' transfer', '').replaceAll(' payment', ''), on: _paymentMethod == e.key, onTap: () => setState(() => _paymentMethod = e.key)),
        ]),
        FormSection(label: 'Details', children: [
          FieldGrid(
            left: HmSelectField(label: 'Due date', value: dstr(_dueDate, year: true), onTap: _pickDueDate),
            right: HmSelectField(label: 'For month', value: '${kMonths[_billing.month - 1]} ${_billing.year}', onTap: _pickBilling),
          ),
          HmField(label: isCash ? 'Receipt no.' : 'Reference / UTR', controller: _transactionId, hint: isCash ? 'Optional' : 'e.g. 4182 7790 1123'),
          HmField(label: 'Notes', controller: _notes, hint: 'Optional', maxLines: 2),
        ]),
        const SizedBox(height: 12),
        HmList(children: [
          ToggleRow(
            icon: 'checkCircle',
            tone: Tone.green,
            title: 'Mark as paid today',
            subtitle: _markPaidNow ? 'Recorded as received on ${dfmt(DateTime.now())}' : 'Saved as a pending due',
            value: _markPaidNow,
            onChanged: (v) => setState(() => _markPaidNow = v),
          ),
          ToggleRow(
            icon: 'chat',
            tone: Tone.green,
            title: 'Send receipt via WhatsApp',
            subtitle: _notifyWhatsapp ? 'Tenant will get a payment confirmation' : 'No WhatsApp message',
            value: _notifyWhatsapp,
            onChanged: (v) => setState(() => _notifyWhatsapp = v),
          ),
        ]),
      ],
    );
  }
}

/// `.ch-opt` method tile.
class _MethodOption extends StatelessWidget {
  const _MethodOption({required this.icon, required this.label, required this.on, required this.onTap});
  final String icon, label;
  final bool on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      button: true,
      selected: on,
      label: label,
      child: Pressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppDurations.press,
          curve: kEase,
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.all(8),
          decoration: hmFieldBox(c, color: on ? c.primarySoft : c.card, radius: 18, ring: on ? HmRing.focus : HmRing.none),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            HmIcon(icon, size: 20, color: on ? c.primary : c.text),
            const SizedBox(height: 6),
            Text(label, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: hmText(12, w: 600, color: on ? c.primary : c.text)),
          ]),
        ),
      ),
    );
  }
}
