import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Push notifications (Firebase Cloud Messaging). Works only once the config
/// files of the real Firebase project are in place:
///   android/app/google-services.json
///   ios/Runner/GoogleService-Info.plist
/// Without them [initialize] says so in the log and the rest of the app works
/// normally, just without push.
///
/// Static on purpose: Firebase calls it from outside the widget tree.
/// `SessionController` sets the callbacks.
class PushNotificationService {
  PushNotificationService._();

  static String? _currentToken;
  static String? get currentToken => _currentToken;

  /// This phone has a (new) token: the server must know it.
  static void Function(String token)? onToken;

  /// Something new is in the notification list.
  static void Function()? onReceived;

  /// Opens what a tapped notification is about.
  static void Function(Map<String, dynamic> data)? onOpen;

  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp();
    } catch (e) {
      debugPrint('[Push] No Firebase config files in this build, so no push notifications. ($e)');
      return;
    }

    // Listeners first: they must work also when there is no connection yet and
    // the token below cannot be fetched.
    try {
      FirebaseMessaging.instance.onTokenRefresh.listen(_useToken);
      FirebaseMessaging.onMessage.listen((_) => onReceived?.call());
      FirebaseMessaging.onMessageOpenedApp.listen((m) => handleTap(m.data));
      // The app was closed and a tap on a notification started it.
      final first = await FirebaseMessaging.instance.getInitialMessage();
      if (first != null) handleTap(first.data);
    } catch (e) {
      debugPrint('[Push] Setup failed: $e');
    }

    try {
      await FirebaseMessaging.instance.requestPermission();
    } catch (e) {
      debugPrint('[Push] Permission request failed: $e');
    }
    await _fetchToken();
  }

  /// The token needs a connection. Without one it is tried again, less and
  /// less often, until it is there.
  static Future<void> _fetchToken([int attempt = 0]) async {
    if (_currentToken != null) return;
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        _useToken(token);
        return;
      }
    } catch (e) {
      debugPrint('[Push] No device token yet: $e');
    }
    final wait = Duration(seconds: 15 * (1 << attempt.clamp(0, 6)));
    Timer(wait, () => unawaited(_fetchToken(attempt + 1)));
  }

  static void _useToken(String token) {
    _currentToken = token;
    onToken?.call(token);
  }

  /// A tap from before Home was on the screen. Opening its screen earlier
  /// would put it above the splash screen, which Home then replaces.
  static Map<String, dynamic>? _pendingTap;
  static bool _isHomeShown = false;

  /// Home is on the screen: opens what was tapped before.
  static void onHomeShown() {
    _isHomeShown = true;
    final pending = _pendingTap;
    _pendingTap = null;
    if (pending != null) onOpen?.call(pending);
  }

  /// Home goes away for a moment (another hostel is opened); [data] opens once
  /// it is back.
  static void openWhenHomeIsBack(Map<String, dynamic> data) {
    _isHomeShown = false;
    _pendingTap = data;
  }

  /// The next person to sign in must not land on this owner's notification.
  static void onSignedOut() {
    _isHomeShown = false;
    _pendingTap = null;
  }

  @visibleForTesting
  static void handleTap(Map<String, dynamic> data) {
    onReceived?.call();
    if (_isHomeShown) {
      onOpen?.call(data);
    } else {
      _pendingTap = data;
    }
  }
}
