import 'package:flutter/services.dart';
import '../l10n/l10n.dart';

/// Per-document-type ID number rules. Mirrors the server's
/// `App\Shared\Utility\DocumentNumberRules` so the app rejects the same
/// numbers the website does — keep the two in sync.
class DocumentNumberRule {
  const DocumentNumberRule({
    required this.label,
    required this.pattern,
    required this.normalize,
    required this.maxLength,
    required this.placeholder,
    required this.hint,
    required this.message,
  });

  final String label;
  final RegExp pattern;

  /// One of `digits`, `compact` (uppercase, no spaces or hyphens) or `text`.
  final String normalize;
  final int maxLength;
  final String placeholder;
  final String hint;
  final String message;

  bool get numericOnly => normalize == 'digits';
}

class DocumentNumberRules {
  DocumentNumberRules._();

  static final RegExp _maskedAadhaar = RegExp(r'^X{4} ?X{4} ?\d{4}$', caseSensitive: false);

  static Map<String, DocumentNumberRule> get _rules => {
    'aadhaar': DocumentNumberRule(
      label: tr('Aadhaar number'),
      pattern: RegExp(r'^(?:[2-9]\d{11}|\d{4})$'),
      normalize: 'digits',
      maxLength: 14,
      placeholder: '1234 5678 9012',
      hint: tr('All 12 digits, or just the last 4'),
      message: tr('Enter the full 12-digit Aadhaar number (it cannot start with 0 or 1), or just its last 4 digits.'),
    ),
    'pan': DocumentNumberRule(
      label: tr('PAN'),
      pattern: RegExp(r'^[A-Z]{5}\d{4}[A-Z]$'),
      normalize: 'compact',
      maxLength: 10,
      placeholder: 'ABCDE1234F',
      hint: tr('10 characters: 5 letters, 4 digits, 1 letter'),
      message: tr('PAN must be 10 characters — 5 letters, 4 digits, 1 letter (e.g. ABCDE1234F).'),
    ),
    'passport': DocumentNumberRule(
      label: tr('Passport number'),
      pattern: RegExp(r'^[A-Z]\d{7}$'),
      normalize: 'compact',
      maxLength: 8,
      placeholder: 'A1234567',
      hint: tr('8 characters: 1 letter + 7 digits'),
      message: tr('Passport number must be 1 letter followed by 7 digits (e.g. A1234567).'),
    ),
    'voter_id': DocumentNumberRule(
      label: tr('Voter ID (EPIC) number'),
      pattern: RegExp(r'^[A-Z]{3}\d{7}$'),
      normalize: 'compact',
      maxLength: 10,
      placeholder: 'ABC1234567',
      hint: tr('10 characters: 3 letters + 7 digits'),
      message: tr('Voter ID must be 3 letters followed by 7 digits (e.g. ABC1234567).'),
    ),
    'driving_license': DocumentNumberRule(
      label: tr('Driving licence number'),
      pattern: RegExp(r'^[A-Z]{2}\d{13}$'),
      normalize: 'compact',
      maxLength: 18,
      placeholder: 'MH12 20110012345',
      hint: tr('15 characters: 2-letter state code + 13 digits'),
      message: tr('Driving licence number must be a 2-letter state code followed by 13 digits (e.g. MH1220110012345).'),
    ),
    'college_id': DocumentNumberRule(
      label: tr('College ID number'),
      pattern: RegExp(r'^[A-Z0-9][A-Z0-9/\-. ]{2,29}$', caseSensitive: false),
      normalize: 'text',
      maxLength: 30,
      placeholder: 'e.g. 21BCE1234',
      hint: tr('3–30 letters or digits'),
      message: tr('College ID must be 3–30 letters or digits (/, -, . and spaces allowed).'),
    ),
    'company_id': DocumentNumberRule(
      label: tr('Employee ID number'),
      pattern: RegExp(r'^[A-Z0-9][A-Z0-9/\-. ]{2,29}$', caseSensitive: false),
      normalize: 'text',
      maxLength: 30,
      placeholder: 'e.g. EMP-00123',
      hint: tr('3–30 letters or digits'),
      message: tr('Employee ID must be 3–30 letters or digits (/, -, . and spaces allowed).'),
    ),
  };

  /// Maps a document type or KYC slot (e.g. `aadhaar_front`) to its rule key.
  static String? ruleKey(String? type) {
    if (type == null) return null;
    final t = type.trim().toLowerCase();
    if (t == 'aadhaar_front' || t == 'aadhaar_back') return 'aadhaar';
    return _rules.containsKey(t) ? t : null;
  }

  static DocumentNumberRule? ruleFor(String? type) {
    final key = ruleKey(type);
    return key == null ? null : _rules[key];
  }

  /// Whether this document type carries a number at all (a selfie doesn't).
  static bool takesNumber(String? type) => ruleFor(type) != null;

  static String normalize(String? type, String raw) {
    final rule = ruleFor(type);
    final v = raw.trim();
    if (rule == null) return v;
    if (rule.normalize == 'digits') {
      if (_maskedAadhaar.hasMatch(v)) return v.toUpperCase();
      return v.replaceAll(RegExp(r'\D'), '');
    }
    if (rule.normalize == 'compact') return v.replaceAll(RegExp(r'[\s\-]'), '').toUpperCase();
    return v.replaceAll(RegExp(r'\s+'), ' ');
  }

  /// Returns an error message, or null when the number is valid (or empty
  /// and not [required]).
  static String? validate(String? type, String raw, {bool required = false}) {
    final rule = ruleFor(type);
    if (rule == null) return null;
    if (raw.trim().isEmpty) return required ? tr('Enter the {0}.', [rule.label]) : null;
    final v = normalize(type, raw);
    if (rule.normalize == 'digits' && _maskedAadhaar.hasMatch(v)) return null;
    return rule.pattern.hasMatch(v) ? null : rule.message;
  }

  /// Keyboard filters that stop the user typing more than the type allows.
  static List<TextInputFormatter> formatters(String? type) {
    final rule = ruleFor(type);
    if (rule == null) return const [];
    return [
      if (rule.numericOnly)
        FilteringTextInputFormatter.allow(RegExp(r'[0-9 Xx]'))
      else if (rule.normalize == 'compact')
        FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9 \-]'))
      else
        FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9/\-. ]')),
      if (!rule.numericOnly) const _UpperCaseFormatter(),
      LengthLimitingTextInputFormatter(rule.maxLength),
    ];
  }

  static TextInputType keyboardType(String? type) =>
      ruleFor(type)?.numericOnly == true ? TextInputType.number : TextInputType.text;
}

class _UpperCaseFormatter extends TextInputFormatter {
  const _UpperCaseFormatter();

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) =>
      newValue.copyWith(text: newValue.text.toUpperCase());
}
