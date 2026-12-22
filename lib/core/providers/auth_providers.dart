import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routes.dart';
import '../../data/models/owner_session.dart';
import '../network/api_client.dart';
import '../network/api_exception.dart';
import '../repositories/otp_auth_repository.dart';
import '../repositories/property_repository.dart';
import '../storage/session_storage.dart';

final sessionStorageProvider = Provider<SessionStorage>((ref) => SessionStorage());

final apiClientProvider = Provider<ApiClient>((ref) {
  final storage = ref.watch(sessionStorageProvider);
  return ApiClient(tokenProvider: storage.readToken);
});

final otpAuthRepositoryProvider = Provider<OtpAuthRepository>((ref) {
  return OtpAuthRepository(ref.watch(apiClientProvider));
});

final propertyRepositoryProvider = Provider<PropertyRepository>((ref) {
  return PropertyRepository(ref.watch(apiClientProvider));
});

final myPropertiesProvider = FutureProvider.autoDispose((ref) {
  return ref.watch(propertyRepositoryProvider).listMyProperties();
});

enum AuthStatus { checking, unauthenticated, authenticated, offline }

class AuthState {
  const AuthState({required this.status, this.session});

  final AuthStatus status;
  final OwnerSession? session;

  static const checking = AuthState(status: AuthStatus.checking);
  static const unauthenticated = AuthState(status: AuthStatus.unauthenticated);
  // A stored token exists but the boot-time properties fetch couldn't
  // confirm it's still valid because the *request itself* failed (no
  // connectivity, timeout, 5xx) — as opposed to the server explicitly
  // rejecting the token with a 401. The token is deliberately left in
  // storage: treating a network hiccup the same as an invalid token would
  // sign owners out on every cold start with a flaky connection.
  static const offline = AuthState(status: AuthStatus.offline);
}

/// Whole-app session state — the splash screen reads it to decide where to
/// route on boot, the OTP screen calls [setAuthenticated] on success, and
/// any screen can call [logout] (including in response to a 401 from the API).
class SessionController extends StateNotifier<AuthState> {
  SessionController(this._ref) : super(AuthState.checking) {
    final client = _ref.read(apiClientProvider);
    client.onUnauthorized = logout;
    client.onSubscriptionRequired = _onSubscriptionRequired;
    _bootstrap();
  }

  final Ref _ref;

  /// Set while the backend is refusing `/api/pg/*` with a 402 (trial or
  /// subscription lapsed, suspended, hostel deactivated). The splash screen
  /// reads it to route to the "subscription required" screen instead of the
  /// shell; cleared by [clearSubscriptionBlock] once access is back.
  String? subscriptionBlockedMessage;
  String? subscriptionBlockedCode;
  bool _blockedScreenShown = false;

  void _onSubscriptionRequired(String? code, String message) {
    subscriptionBlockedCode = code;
    subscriptionBlockedMessage = message;
    // While booting, the splash screen routes once the state settles; after
    // that, a 402 can come from any screen, so jump to the block screen once
    // (concurrent requests all 402 at the same time).
    if (state.status != AuthStatus.authenticated || _blockedScreenShown) return;
    _blockedScreenShown = true;
    AppRoutes.navigatorKey.currentState
        ?.pushNamedAndRemoveUntil(AppRoutes.subscriptionBlocked, (route) => false);
  }

  /// Called by the block screen once the owner's access is confirmed again.
  void clearSubscriptionBlock() {
    subscriptionBlockedCode = null;
    subscriptionBlockedMessage = null;
    _blockedScreenShown = false;
  }

  /// Marks the block screen as on-screen (the splash screen navigates there
  /// itself), so a further 402 doesn't push it a second time.
  void markSubscriptionBlockShown() => _blockedScreenShown = true;

  Future<void> _bootstrap() async {
    final storage = _ref.read(sessionStorageProvider);
    try {
      final token = await storage.readToken();
      final cachedOwner = await storage.readOwnerJson();
      if (token == null || cachedOwner == null) {
        state = AuthState.unauthenticated;
        return;
      }

      final session = OwnerSession.fromJson(cachedOwner);

      try {
        // There is no dedicated `/api/pg/me` — listing properties doubles as
        // the "is this token still valid" check.
        await _ref.read(propertyRepositoryProvider).listMyProperties();
        state = AuthState(status: AuthStatus.authenticated, session: session);
      } on ApiException catch (e) {
        if (e.isAuthError) {
          await storage.clear();
          state = AuthState.unauthenticated;
        } else if (e.isSubscriptionBlocked) {
          // The token is fine — the hostel subscription is not. Signed in, but
          // the splash screen sends the owner to the block screen
          // (subscriptionBlockedMessage was set by the 402 callback).
          state = AuthState(status: AuthStatus.authenticated, session: session);
        } else {
          state = AuthState.offline;
        }
      }
    } catch (_) {
      state = AuthState.unauthenticated;
    }
  }

  /// Re-runs the boot-time session check — used by the splash screen's
  /// "Retry" action after an [AuthStatus.offline] result.
  Future<void> retryBootstrap() => _bootstrap();

  Future<void> setAuthenticated(String token, OwnerSession session) async {
    final storage = _ref.read(sessionStorageProvider);
    await storage.saveToken(token);
    await storage.saveOwnerJson(session.toJson());
    state = AuthState(status: AuthStatus.authenticated, session: session);
  }

  Future<void> logout() async {
    // Guards against a burst of concurrent 401s each re-triggering the whole
    // logout sequence.
    if (state.status != AuthStatus.authenticated) return;
    state = AuthState.unauthenticated;
    clearSubscriptionBlock();
    await _ref.read(sessionStorageProvider).clear();

    AppRoutes.navigatorKey.currentState
        ?.pushNamedAndRemoveUntil(AppRoutes.phoneLogin, (route) => false);
  }
}

final sessionControllerProvider = StateNotifierProvider<SessionController, AuthState>((ref) {
  return SessionController(ref);
});
