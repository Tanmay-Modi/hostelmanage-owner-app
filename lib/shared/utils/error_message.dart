import '../../core/network/api_exception.dart';

/// Turns any caught error into text safe to show a user — an [ApiException]'s
/// own [ApiException.displayMessage] is already server-written for display,
/// while any other error (a raw [DioException], a parsing error, etc.) is
/// replaced with [fallback] instead of being interpolated directly, which
/// would otherwise leak a technical/internal message to the screen.
String friendlyErrorMessage(Object error, [String fallback = 'Something went wrong. Please try again.']) {
  return error is ApiException ? error.displayMessage : fallback;
}
