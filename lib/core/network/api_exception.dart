/// Mirrors the Symfony backend's error envelope
/// (`App\Shared\Utility\ApiResponseHelper::error/validationError`):
/// `{success:false, message, code?}` or `{success:false, message, errors:{field:[...]}}`.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.code,
    this.fieldErrors,
  });

  final String message;
  final int? statusCode;
  final String? code;
  final Map<String, List<String>>? fieldErrors;

  /// True for both an expired token (`TOKEN_EXPIRED`) and an invalid one
  /// (`TOKEN_INVALID`) — either way the stored session is no longer usable
  /// and the caller should sign the owner out.
  bool get isAuthError => statusCode == 401;

  /// The field-specific messages when present (a 422 validation failure),
  /// flattened for a snackbar — otherwise falls back to the generic
  /// top-level `message`.
  String get displayMessage {
    if (fieldErrors == null || fieldErrors!.isEmpty) return message;
    return fieldErrors!.values.expand((messages) => messages).join('\n');
  }

  @override
  String toString() => message;
}
