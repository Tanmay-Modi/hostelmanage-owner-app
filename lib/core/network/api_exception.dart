import '../l10n/l10n.dart';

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

  /// The backend answers 402 on every `/api/pg/*` business endpoint once the
  /// owner's trial/subscription has lapsed, been suspended, or the hostel
  /// was deactivated (`RequirePgApiSubscriptionSubscriber`). [code] is one of
  /// `TRIAL_EXPIRED`, `SUBSCRIPTION_EXPIRED`, `SUBSCRIPTION_SUSPENDED`,
  /// `SUBSCRIPTION_HALTED`, `PLAN_UNAVAILABLE`, `HOSTEL_DEACTIVATED`,
  /// `RENEWAL_REQUIRED` or `PAYMENT_REQUIRED`. The token itself is still valid.
  bool get isSubscriptionBlocked => statusCode == 402;

  /// The shared demo owner account can't change account-level settings or
  /// send broadcasts (`DemoAccountGuardSubscriber`).
  bool get isDemoReadOnly => code == 'DEMO_ACCOUNT_READ_ONLY';

  /// The field-specific messages when present (a 422 validation failure),
  /// flattened for a snackbar — otherwise falls back to the generic
  /// top-level `message`.
  String get displayMessage {
    if (fieldErrors == null || fieldErrors!.isEmpty) return message;
    return fieldErrors!.values.expand((messages) => messages).join('\n');
  }

  /// A plain-language message for a failure whose response carried none.
  static String fallbackFor(int? status) => switch (status) {
        400 || 422 => tr('Some details are not valid. Please check the form and try again.'),
        401 => tr('Your session has expired. Please sign in again.'),
        402 => tr('Your Hostel Manage subscription is not active. Please renew to continue.'),
        403 => tr('You don’t have permission to do this.'),
        404 => tr('We couldn’t find what you were looking for. It may have been removed.'),
        409 => tr('This conflicts with existing data. Please refresh and try again.'),
        429 => tr('Too many attempts. Please wait a moment and try again.'),
        final s? when s >= 500 => tr('The server ran into a problem. Please try again in a moment.'),
        _ => tr('Something went wrong. Please try again.'),
      };

  @override
  String toString() => message;
}
