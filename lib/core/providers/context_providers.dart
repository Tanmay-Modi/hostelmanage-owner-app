import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Lifecycle-safe access to providers from async UI code.
extension HmProvidersX on BuildContext {
  /// The app's [ProviderContainer]. Read it before an `await` and use it after:
  /// unlike a widget's `ref`, it stays valid when the widget is disposed while
  /// the request is in flight (the user navigated away, a sheet closed), so
  /// follow-up work such as refreshing a list still happens instead of
  /// throwing "Cannot use ref after the widget was disposed".
  ProviderContainer get providers => ProviderScope.containerOf(this, listen: false);
}
