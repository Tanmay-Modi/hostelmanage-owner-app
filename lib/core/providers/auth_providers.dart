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
    _ref.read(apiClientProvider).onUnauthorized = logout;
    _bootstrap();
  }

  final Ref _ref;

  Future<void> _bootstrap() async {
    final storage = _ref.read(sessionStorageProvider);
    final token = await storage.readToken();
    final cachedOwner = await storage.readOwnerJson();
    if (token == null || cachedOwner == null) {
      state = AuthState.unauthenticated;
      return;
    }

    final session = OwnerSession.fromJson(cachedOwner);

    try {
      // There's no dedicated `/api/pg/me` — listing properties doubles as
      // the "is this token still valid" check.
      await _ref.read(propertyRepositoryProvider).listMyProperties();
      state = AuthState(status: AuthStatus.authenticated, session: session);
    } on ApiException catch (e) {
      if (e.isAuthError) {
        await storage.clear();
        state = AuthState.unauthenticated;
      } else {
        state = AuthState.offline;
      }
    } catch (_) {
      state = AuthState.offline;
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
    await _ref.read(sessionStorageProvider).clear();

    AppRoutes.navigatorKey.currentState
        ?.pushNamedAndRemoveUntil(AppRoutes.phoneLogin, (route) => false);
  }
}

final sessionControllerProvider = StateNotifierProvider<SessionController, AuthState>((ref) {
  return SessionController(ref);
});
