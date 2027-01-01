import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/utils/idempotency.dart';
import '../../../data/models/payment.dart';
import '../../../shared/ui/ui.dart';
import '../payment_math.dart';
import '../widgets/payment_ui.dart';
import '../../../core/l10n/l10n.dart';

/// `A.recordPayment` form (amount > 0, due date required).
///
/// When the chosen month has an open bill, the server adds the money to it, so
/// the amount starts with what is left of that bill and may be a part of it.
class RecordPaymentScreen extends ConsumerStatefulWidget {
  const RecordPaymentScreen({super.key, required this.bookingId, required this.tenantId, required this.tenantName, this.roomNumber, this.suggestedAmount, this.bill});

  final String bookingId;
  final String tenantId;

  /// The bill this was opened from: the money is added to that one.
  final Payment? bill;
  final String tenantName;
  final String? roomNumber;
  final double? suggestedAmount;

  @override
  ConsumerState<RecordPaymentScreen> createState() => _RecordPaymentScreenState();
}

class _RecordPaymentScreenState extends ConsumerState<RecordPaymentScreen> {
  final _amount = TextEditingController();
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

  /// The owner chose an amount, which must not be replaced by a suggestion.
  bool _chosen = false;

  static String _iso(DateTime d) => d.toIso8601String().split('T').first;
  String get _billingPeriod => '${_billing.year}-${_billing.month.toString().padLeft(2, '0')}';

  String get _billingMonth => kFullMonths[_billing.month - 1];

  /// Sent with every try of the same save, so a lost answer can't record the
  /// money twice.
  String _key = newIdempotencyKey();
  String? _keyFor;

  /// The bill the money goes to: the chosen one, or else the open one of the
  /// chosen month.
  Payment? _openBill(List<Payment>? all) {
    final chosen = widget.bill;
    if (chosen != null) return all?.where((p) => p.id == chosen.id).firstOrNull ?? chosen;
    return all == null ? null : tenantRent(widget.tenantId, widget.tenantName, widget.roomNumber, all).openBill(_billing);
  }

  @override
  void initState() {
    super.initState();
    final chosen = widget.bill;
    if (chosen != null) {
      _billing = paymentMonth(chosen) ?? _billing;
      _dueDate = chosen.dueDate;
    }
    ref.listenManual(paymentsProvider, (_, _) => _suggestAmount(), fireImmediately: true);
  }

  void _suggestAmount() {
    if (_chosen) return;
    final bill = _openBill(ref.read(paymentsProvider).valueOrNull);
    final v = bill == null ? widget.suggestedAmount : leftToPay(bill);
    _amount.text = v == null ? '' : _plain(v);
  }

  void _choose(String amount) {
    _amount.text = amount;
    _amountChanged();
  }

  void _amountChanged() => setState(() {
        _chosen = true;
        _amountErr = null;
      });

  /// 3500, or 3500.50 when there are paise.
  static String _plain(double v) => v.toStringAsFixed(v == v.roundToDouble() ? 0 : 2);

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
      title: tr('Billing period'),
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
    if (v == null || !mounted) return;
    setState(() => _billing = v);
    _suggestAmount();
  }

  Future<void> _submit() async {
    final providers = context.providers;
    FocusScope.of(context).unfocus();
    final value = double.tryParse(_amount.text.trim());
    if (value == null || value <= 0) {
      setState(() {
        _amountErr = tr('Enter the amount received');
        _shake++;
      });
      return;
    }
    final bill = _openBill(ref.read(paymentsProvider).valueOrNull);
    if (widget.bill != null && value > leftToPay(bill!) + .005) {
      setState(() {
        _amountErr = tr('Only {0} is left to pay on this bill.', [inr(leftToPay(bill))]);
        _shake++;
      });
      return;
    }
    if (_markPaidNow && bill != null && value > leftToPay(bill) + .005) {
      final left = inr(leftToPay(bill));
      final sure = await confirmDialog(
        context,
        title: tr('More than is left to pay'),
        message: tr('Only {0} is left to pay for {1}. If you save {2}, it becomes a separate payment and the {3} stays open.', [left, _billingMonth, inr(value), left]),
        ok: tr('Save'),
        cancel: tr('Change'),
        tone: Tone.amber,
        danger: false,
      );
      if (!sure || !mounted) return;
    }
    setState(() {
      _amountErr = null;
      _saving = true;
    });
    final nav = Navigator.of(context);
    try {
      final repo = ref.read(paymentRepositoryProvider);
      final reference = _transactionId.text.trim().isEmpty ? null : _transactionId.text.trim();
      final notes = _notes.text.trim().isEmpty ? null : _notes.text.trim();
      // Something else was filled in, so this is not the same save again.
      final what = '$value|$_dueDate|$_billingPeriod|$_paymentMethod|$_markPaidNow|$_notifyWhatsapp|$reference|$notes';
      if (_keyFor != null && _keyFor != what) _key = newIdempotencyKey();
      _keyFor = what;
      final toBill = _markPaidNow && bill?.bookingId != null && value <= leftToPay(bill!) + .005;
      final saved = toBill
          ? await repo.receive(
              bill.id,
              amount: value,
              paymentMethod: _paymentMethod,
              paidAt: _iso(DateTime.now()),
              transactionId: reference,
              notes: notes,
              notifyWhatsapp: _notifyWhatsapp,
              idempotencyKey: _key,
            )
          : await repo.create(
            isPaid: _markPaidNow,
            idempotencyKey: _key,
            bookingId: widget.bookingId,
            amount: value,
            dueDate: _dueDate,
            paymentMethod: _paymentMethod,
            billingPeriod: _billingPeriod,
            paidAt: _markPaidNow ? _iso(DateTime.now()) : null,
            transactionId: reference,
            notes: notes,
            notifyWhatsapp: _notifyWhatsapp && _markPaidNow,
          );
      providers.invalidate(paymentsProvider);
      if (!mounted) return;
      nav.pop(true);
      if (nav.mounted) {
        final received = saved['status'] == 'paid' || saved['status'] == 'partial';
        final left = (saved['balance_amount'] as num?)?.toDouble() ?? 0;
        fire(showSuccessSheet(
          nav.context,
          title: !received ? tr('Due added') : left > 0 ? tr('Part payment recorded') : tr('Payment recorded'),
          message: received
              ? tr('{0} from {1} via {2} for {3}.{4}', [inr(value), widget.tenantName, methodLabel(_paymentMethod), _billingMonth, left > 0 ? tr(' {0} is left to pay.', [inr(left)]) : ''])
              : tr('{0} is now due from {1} on {2}.', [inr(value), widget.tenantName, dstr(_dueDate)]),
        ));
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 409 || e.statusCode == 422) {
        _keyFor = null;
        _key = newIdempotencyKey();
        // Refused: the bill may have changed since it was loaded. The reason
        // stays on the form, where a toast would be gone too soon.
        providers.invalidate(paymentsProvider);
        setState(() {
          _amountErr = e.displayMessage;
          _shake++;
        });
      } else {
        showToast(context, e.displayMessage, kind: ToastKind.error);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final rent = widget.suggestedAmount;
    final payments = ref.watch(paymentsProvider);
    final loading = payments.isLoading && !payments.hasValue;
    final bill = _openBill(payments.valueOrNull);
    final whole = bill == null ? rent : leftToPay(bill);
    final quick = <double>{if (whole != null && whole > 0) ...[whole, (whole / 2).roundToDouble()]}.toList();
    final value = double.tryParse(_amount.text.trim()) ?? 0;
    final smaller = value > 0 && whole != null && value < whole - .005;
    final isCash = _paymentMethod == 'cash';
    return HmScreen(
      title: tr('Record payment'),
      large: false,
      modal: true,
      hideTabBar: true,
      backLabel: tr('Cancel'),
      sticky: HmButton(label: tr('Save payment'), block: true, loading: _saving, loadingLabel: tr('Saving…'), onTap: _saving || loading ? null : _submit),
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
                if (rent != null) Text(tr('Monthly rent {0}', [inr(rent)]), style: T.liSub(context)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        Shake(
          trigger: _shake,
          child: Column(children: [
            Text(_markPaidNow ? tr('Amount received') : tr('Amount due'), style: hmText(12, w: 600, color: c.text2)),
            Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
              Text('₹', style: hmText(28, w: 700, color: c.text2)),
              SizedBox(
                width: 200,
                child: TextField(
                  controller: _amount,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                  textAlign: TextAlign.center,
                  onChanged: (_) => _amountChanged(),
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
            if (bill != null && isPartPaid(bill))
              Text(tr('{0} of {1} already received for {2}', [inr(receivedAmount(bill)), inr(bill.amount), _billingMonth]), textAlign: TextAlign.center, style: T.small(context, color: c.text2)),
            if (widget.bill != null && !isPartPaid(widget.bill!))
              Text(tr('For the {0} bill of {1}', [_billingMonth, inr(widget.bill!.amount)]), textAlign: TextAlign.center, style: T.small(context, color: c.text2)),
            if (_markPaidNow && smaller && bill != null)
              Text(tr('{0} stays open on the {1} bill.', [inr(whole - value), _billingMonth]), textAlign: TextAlign.center, style: T.small(context, color: c.text2)),
            if (_markPaidNow && smaller && bill == null && payments.hasValue)
              Text(
                tr('There is no open bill for {0}, so {1} is saved as a bill of its own that is fully paid. To keep the rest open, first save the whole rent with “Mark as paid today” switched off, and then record this amount.', [_billingMonth, inr(value)]),
                textAlign: TextAlign.center,
                style: T.small(context, color: c.warning),
              ),
          ]),
        ),
        if (quick.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(alignment: WrapAlignment.center, spacing: 6, children: [
            for (final v in quick) HmChip(label: inr(v), onTap: () => _choose(_plain(v))),
          ]),
        ],
        GroupLabel(tr('Payment method'), margin: const EdgeInsets.fromLTRB(4, 18, 4, 8)),
        Grid(columns: 4, gap: 8, children: [
          for (final e in kPaymentMethods.entries) _MethodOption(icon: methodIcon(e.key), label: shortMethodLabel(e.key), on: _paymentMethod == e.key, onTap: () => setState(() => _paymentMethod = e.key)),
        ]),
        FormSection(label: tr('Details'), children: [
          if (widget.bill == null) FieldGrid(
            left: HmSelectField(label: tr('Due date'), value: dstr(_dueDate, year: true), onTap: _pickDueDate),
            right: HmSelectField(label: tr('For month'), value: '${kMonths[_billing.month - 1]} ${_billing.year}', onTap: _pickBilling),
          ),
          HmField(label: isCash ? tr('Receipt no.') : tr('Reference / UTR'), controller: _transactionId, hint: isCash ? tr('Optional') : 'e.g. 4182 7790 1123'),
          HmField(label: tr('Notes'), controller: _notes, hint: tr('Optional'), maxLines: 2),
        ]),
        const SizedBox(height: 12),
        HmList(children: [
          if (widget.bill == null) ToggleRow(
            icon: 'checkCircle',
            tone: Tone.green,
            title: tr('Mark as paid today'),
            subtitle: _markPaidNow ? tr('Recorded as received on {0}', [dfmt(DateTime.now())]) : tr('Saved as a pending due'),
            value: _markPaidNow,
            onChanged: (v) => setState(() => _markPaidNow = v),
          ),
          if (_markPaidNow) ToggleRow(
            icon: 'chat',
            tone: Tone.green,
            title: tr('Send receipt via WhatsApp'),
            subtitle: _notifyWhatsapp ? tr('Tenant will get a payment confirmation') : tr('No WhatsApp message'),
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
