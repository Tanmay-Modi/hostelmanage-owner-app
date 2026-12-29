import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../shared/ui/ui.dart';

/// What Razorpay needs to send an owner their share of online payments. The
/// owner gives it once, for all their hostels.
class PayoutFormData {
  PayoutFormData(Map<String, String> suggested, {this.onlyThisHostel = false}) : savedDigits = suggested['saved_digits'] ?? '' {
    suggested.forEach((field, value) => _text[field]?.text = value);
    // Razorpay takes an email only once, and the main account has it already.
    if (onlyThisHostel) _text['email']!.clear();
  }

  final bool onlyThisHostel;

  /// The end of the account number saved in "Bank details"; an empty number uses that one.
  final String savedDigits;
  final _text = {
    for (final field in ['holder', 'account', 'account_again', 'ifsc', 'legal_name', 'contact_name', 'email', 'phone', 'pan', 'business_pan', 'gstin']) field: TextEditingController(),
  };
  String businessType = 'individual';
  bool agree = false;
  final Set<String> bad = {};

  /// A company, partnership or trust has its own PAN and a GSTIN.
  bool get isRegistered => businessType != 'individual' && businessType != 'proprietorship';

  String _value(String field) => _text[field]!.text.trim();

  /// Marks the fields to fix and returns the first problem, or null. The
  /// server checks everything again.
  String? validate() {
    bad.clear();
    String? err;
    void need(String field, bool ok, String msg) {
      if (ok) return;
      bad.add(field);
      err ??= msg;
    }

    need('holder', _value('holder').length >= 3, 'Enter the account holder name');
    final saved = savedDigits.isNotEmpty && _value('account').isEmpty;
    need('account', saved || RegExp(r'^\d{9,18}$').hasMatch(_value('account')), 'Account number must be 9–18 digits');
    need('account_again', _value('account') == _value('account_again'), 'The two account numbers are not the same');
    need('ifsc', RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$').hasMatch(_value('ifsc').toUpperCase()), 'Enter a valid 11-character IFSC code');
    need('pan', RegExp(r'^[A-Z]{3}P[A-Z]\d{4}[A-Z]$').hasMatch(_value('pan').toUpperCase()), 'Enter the personal PAN of the owner, like ABCPE1234F');
    if (isRegistered) {
      need('business_pan', RegExp(r'^[A-Z]{3}[CHFATBJGL][A-Z]\d{4}[A-Z]$').hasMatch(_value('business_pan').toUpperCase()), 'Enter the PAN of the business, not of a person');
      need('gstin', _value('gstin').length == 15, 'Enter the 15-character GSTIN');
    }
    need('email', RegExp(r'^\S+@\S+\.\S+$').hasMatch(_value('email')), 'Enter a valid email address');
    need('agree', agree, 'Please tick the box to go on');
    return err;
  }

  /// Marks what the server did not accept.
  void markErrors(Map<String, List<String>>? errors) => bad.addAll((errors ?? const {}).keys);

  Map<String, String> toJson() => {
        for (final field in _text.keys)
          if (_value(field).isNotEmpty && (isRegistered || (field != 'business_pan' && field != 'gstin')))
            field: ['ifsc', 'pan', 'business_pan', 'gstin'].contains(field) ? _value(field).toUpperCase() : _value(field),
        'business_type': businessType,
      };

  void dispose() {
    for (final c in _text.values) {
      c.dispose();
    }
  }
}

class PayoutFormFields extends StatelessWidget {
  const PayoutFormFields({super.key, required this.data, required this.onChanged, required this.businessTypes});

  final PayoutFormData data;
  final VoidCallback onChanged;
  final Map<String, String> businessTypes;

  Future<void> _pickType(BuildContext context) async {
    final type = await showHmSheet<String>(
      context,
      title: 'Type of business',
      builder: (ctx) => HmList(inSheet: true, children: [
        for (final t in businessTypes.entries) HmListItem(title: t.value, onTap: () => Navigator.of(ctx).pop(t.key)),
      ]),
    );
    if (type == null) return;
    data.businessType = type;
    data.bad.removeAll(['business_type', 'business_pan', 'gstin']);
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    HmField field(String name, String label, {String? hint, int max = 150, bool code = false, TextInputType? keyboard}) => HmField(
          label: label,
          hint: hint,
          controller: data._text[name],
          keyboardType: keyboard,
          textCapitalization: code ? TextCapitalization.characters : keyboard == null ? TextCapitalization.words : TextCapitalization.none,
          inputFormatters: [
            LengthLimitingTextInputFormatter(max),
            if (keyboard == TextInputType.number) FilteringTextInputFormatter.digitsOnly,
          ],
          error: data.bad.contains(name),
          onChanged: (_) {
            if (data.bad.remove(name)) onChanged();
          },
        );
    final saved = data.savedDigits;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      FormSection(label: 'Bank account', children: [
        field('holder', 'Account holder name', hint: 'As in the bank'),
        field('account', 'Account number', hint: saved.isEmpty ? null : 'Empty: the saved one, ending in $saved', max: 18, keyboard: TextInputType.number),
        field('account_again', 'Account number again', max: 18, keyboard: TextInputType.number),
        field('ifsc', 'IFSC', hint: 'HDFC0001234', max: 11, code: true),
      ]),
      FormSection(label: 'Details for Razorpay', children: [
        HmSelectField(label: 'Type of business', value: businessTypes[data.businessType], error: data.bad.contains('business_type'), onTap: () => _pickType(context)),
        field('pan', "Owner's PAN", hint: 'ABCPE1234F', max: 10, code: true),
        if (data.isRegistered) ...[
          field('business_pan', 'PAN of the business', max: 10, code: true),
          field('gstin', 'GSTIN', max: 15, code: true),
        ],
        field('legal_name', 'Legal name', hint: 'As on the PAN or registration'),
        field('contact_name', 'Full name of the owner', hint: 'As on the PAN'),
        field('email', 'Email', hint: data.onlyThisHostel ? 'Not the one of your main account' : 'For messages about your payouts', max: 180, keyboard: TextInputType.emailAddress),
        field('phone', 'Mobile number', hint: '10 digits', max: 15, keyboard: TextInputType.phone),
      ]),
      const SizedBox(height: 10),
      HmList(children: [
        HmCheckRow(
          checked: data.agree,
          onTap: () {
            data.agree = !data.agree;
            data.bad.remove('agree');
            onChanged();
          },
          child: Text(
            "These details may be sent to Razorpay to check them, and I accept Razorpay's terms for receiving payments. We don't keep the PAN.",
            style: hmText(13.5, color: data.bad.contains('agree') ? context.c.danger : context.c.text2),
          ),
        ),
      ]),
    ]);
  }
}
