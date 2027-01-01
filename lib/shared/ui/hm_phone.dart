import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'hm_inputs.dart';
import '../../core/l10n/l10n.dart';

/// Indian mobile numbers: the one place that knows the `+91` default, the
/// 10-digit rule and how numbers are stored (E.164, e.g. `+919825041873`).
abstract final class IndianPhone {
  static const countryCode = '+91';
  static const length = 10;

  /// Digits only, at most 10: the field never holds anything else, so no
  /// helper text is needed to explain the limit.
  static final List<TextInputFormatter> formatters = [
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(length),
  ];

  /// The 10 local digits of a stored number (`+91 98250 41873`, `919825041873`,
  /// `09825041873` or `9825041873`), for pre-filling a field.
  static String local(String? raw) {
    var d = (raw ?? '').replaceAll(RegExp(r'\D'), '');
    if (d.length == 12 && d.startsWith('91')) d = d.substring(2);
    if (d.length == 11 && d.startsWith('0')) d = d.substring(1);
    return d.length > length ? d.substring(d.length - length) : d;
  }

  /// `+91` + the 10 digits, or null when the field is empty.
  static String? e164(String local10) {
    final d = local(local10);
    return d.isEmpty ? null : '$countryCode$d';
  }

  /// A user-facing message, or null when [value] is valid (or empty and not
  /// [required]).
  static String? validate(String? value, {bool required = true}) {
    final d = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (d.isEmpty) return required ? tr('Enter your 10-digit mobile number') : null;
    if (d.length != length) return tr('Mobile number must be exactly 10 digits');
    if (!RegExp(r'^[6-9]').hasMatch(d)) return tr('Enter a valid mobile number starting with 6, 7, 8 or 9');
    return null;
  }
}

/// The app's mobile-number field: `+91` prefix, number keypad, digits only,
/// 10 digits max. [errorText] stays under the field until the caller clears
/// it (typically from [onChanged], once the user edits the number).
class HmPhoneField extends StatelessWidget {
  const HmPhoneField({
    super.key,
    required this.controller,
    this.label,
    this.hint = '98250 41873',
    this.errorText,
    this.error = false,
    this.onChanged,
    this.inSheet = false,
    this.enabled = true,
  });

  final TextEditingController controller;
  final String? label;
  final String hint;
  final String? errorText;

  /// Outline the field as invalid without a message under it (for forms that
  /// show one summary message).
  final bool error;
  final ValueChanged<String>? onChanged;
  final bool inSheet;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      HmField(
        label: label ?? tr('Mobile number'),
        hint: hint,
        controller: controller,
        prefixText: IndianPhone.countryCode,
        keyboardType: TextInputType.number,
        inputFormatters: IndianPhone.formatters,
        error: error || errorText != null,
        onChanged: onChanged,
        inSheet: inSheet,
        enabled: enabled,
      ),
      if (errorText != null) FieldError(errorText!),
    ]);
  }
}
