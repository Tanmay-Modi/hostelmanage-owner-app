import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../shared/ui/ui.dart';
import 'payment_ui.dart';
import '../../../core/l10n/l10n.dart';

/// Money given back to a tenant, as the owner filled it in.
typedef MoneyBack = ({double amount, String method, String date, String? reference});

String isoDay(DateTime d) => d.toIso8601String().split('T').first;

/// Asks how money was given back. Null when the owner closes the sheet. With
/// [fixed] the whole [amount] was given back, else it may be a part of it.
Future<MoneyBack?> askMoneyBack(BuildContext context, {required String title, required String message, required double amount, bool fixed = true, bool askDate = false}) =>
    showHmSheet<MoneyBack>(context, title: title, builder: (_) => _MoneyBackForm(message: message, amount: amount, fixed: fixed, askDate: askDate));

class _MoneyBackForm extends StatefulWidget {
  const _MoneyBackForm({required this.message, required this.amount, required this.fixed, required this.askDate});
  final String message;
  final double amount;
  final bool fixed, askDate;
  @override
  State<_MoneyBackForm> createState() => _MoneyBackFormState();
}

class _MoneyBackFormState extends State<_MoneyBackForm> {
  late final _amount = TextEditingController(text: widget.amount.toStringAsFixed(widget.amount == widget.amount.roundToDouble() ? 0 : 2));
  final _reference = TextEditingController();
  String _method = 'cash';
  String _date = isoDay(DateTime.now());
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _reference.dispose();
    super.dispose();
  }

  void _save() {
    final value = widget.fixed ? widget.amount : double.tryParse(_amount.text.trim()) ?? 0;
    if (value <= 0 || value > widget.amount + .005) {
      setState(() => _error = tr('Enter an amount up to {0}', [inr(widget.amount)]));
      return;
    }
    final reference = _reference.text.trim();
    Navigator.of(context).pop((amount: value, method: _method, date: _date, reference: reference.isEmpty ? null : reference));
  }

  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(widget.message, style: T.small(context, color: context.c.text2)),
        const SizedBox(height: 12),
        if (!widget.fixed) ...[
          HmField(
            label: tr('Amount'),
            controller: _amount,
            inSheet: true,
            prefixText: '₹',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
            error: _error != null,
            onChanged: (_) => setState(() => _error = null),
          ),
          if (_error != null) FieldError(_error!),
          const SizedBox(height: 10),
        ],
        PaidBackFields(
          method: _method,
          date: widget.askDate ? _date : null,
          reference: _reference,
          inSheet: true,
          onMethod: (v) => setState(() => _method = v),
          onDate: (v) => setState(() => _date = v),
        ),
        const SizedBox(height: 16),
        HmButton(label: tr('Save refund'), block: true, onTap: _save),
      ]);
}

/// How, when and with which reference money was given back.
class PaidBackFields extends StatelessWidget {
  const PaidBackFields({super.key, required this.method, required this.reference, required this.onMethod, required this.onDate, this.date, this.inSheet = false});
  final String method;

  /// Null when the day isn't asked.
  final String? date;
  final TextEditingController reference;
  final ValueChanged<String> onMethod, onDate;
  final bool inSheet;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        HmSelectField(
          label: tr('Paid back by'),
          value: methodLabel(method),
          inSheet: inSheet,
          onTap: () async {
            final v = await pickPaymentMethod(context, method);
            if (v != null) onMethod(v);
          },
        ),
        if (date != null) ...[
          const SizedBox(height: 10),
          HmSelectField(
            label: tr('Refund date'),
            value: dstr(date, year: true),
            inSheet: inSheet,
            onTap: () async {
              final now = DateTime.now();
              final v = await showDatePicker(context: context, initialDate: DateTime.tryParse(date!) ?? now, firstDate: DateTime(2020), lastDate: now);
              if (v != null) onDate(isoDay(v));
            },
          ),
        ],
        const SizedBox(height: 10),
        HmField(label: tr('Reference (optional)'), controller: reference, hint: tr('UTR or cheque number'), inSheet: inSheet, maxLength: 100),
      ]);
}

Future<String?> pickPaymentMethod(BuildContext context, String current) => showHmSheet<String>(
      context,
      title: tr('Payment method'),
      builder: (ctx) => HmList(inSheet: true, inset: 14, children: [
        for (final e in kPaymentMethods.entries)
          HmCheckRow(
            radio: true,
            checked: e.key == current,
            onTap: () => Navigator.of(ctx).pop(e.key),
            child: Text(e.value, style: hmText(15, w: 600, color: ctx.c.text)),
          ),
      ]),
    );

/// Asks for a reason; null when the owner closes the sheet.
Future<String?> askReason(BuildContext context, {required String title, required String message, required String ok, String? label, bool required = true}) =>
    showHmSheet<String>(context, title: title, builder: (_) => _ReasonForm(message: message, ok: ok, label: label ?? tr('Reason'), required: required));

class _ReasonForm extends StatefulWidget {
  const _ReasonForm({required this.message, required this.ok, required this.label, required this.required});
  final String message, ok, label;
  final bool required;
  @override
  State<_ReasonForm> createState() => _ReasonFormState();
}

class _ReasonFormState extends State<_ReasonForm> {
  final _reason = TextEditingController();
  bool _missing = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(widget.message, style: T.small(context, color: context.c.text2)),
        const SizedBox(height: 12),
        HmField(
          label: widget.label,
          controller: _reason,
          inSheet: true,
          maxLines: 3,
          maxLength: 500,
          textCapitalization: TextCapitalization.sentences,
          error: _missing,
          onChanged: (_) => setState(() => _missing = false),
        ),
        if (_missing) FieldError(tr('Please write a reason')),
        const SizedBox(height: 16),
        HmButton(
          label: widget.ok,
          kind: BtnKind.danger,
          block: true,
          onTap: () {
            final reason = _reason.text.trim();
            if (reason.isEmpty && widget.required) {
              setState(() => _missing = true);
            } else {
              Navigator.of(context).pop(reason);
            }
          },
        ),
      ]);
}
