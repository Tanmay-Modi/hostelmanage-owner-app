import 'dart:async';

import 'package:dio/dio.dart' show Options;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/notification_target.dart';
import '../../app/routes.dart';
import '../../data/models/owner_session.dart';
import '../../data/models/property.dart';
import '../network/api_client.dart';
import '../network/api_exception.dart';
import '../repositories/otp_auth_repository.dart';
import '../repositories/property_repository.dart';
import '../services/push_notification_service.dart';
import '../../shared/ui/hm_scaffold.dart' show HmPageRoute;
import '../storage/session_storage.dart';
import 'data_providers.dart';
import 'prefs_provider.dart';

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

/// The owner's hostels. Kept for the whole session, since every request needs
/// to know the current one; [SessionController] reloads it on sign-in.
final myPropertiesProvider = FutureProvider((ref) {
  return ref.watch(propertyRepositoryProvider).listMyProperties();
});

/// The hostel the app is showing: the owner's saved choice or, when nothing
/// is saved or that hostel is gone, the one last used on the website, or
/// else the oldest one.
final selectedPropertyProvider = FutureProvider<Property?>((ref) async {
  await ref.read(selectedPropertyIdPrefProvider.notifier).loaded;
  final savedId = ref.watch(selectedPropertyIdPrefProvider);
  final properties = await ref.watch(myPropertiesProvider.future);
  if (properties.isEmpty) return null;
  final known = properties.where((p) => p.id == savedId).firstOrNull ?? properties.where((p) => p.isCurrent).firstOrNull;
  if (known != null) return known;
  final dated = properties.where((p) => p.createdAt != null).toList()..sort((a, b) => a.createdAt!.compareTo(b.createdAt!));
  return dated.isNotEmpty ? dated.first : properties.first;
});

/// Id of [selectedPropertyProvider] (kept under its old name: every
/// property-scoped repository call goes through it).
final myFirstPropertyIdProvider = FutureProvider((ref) async {
  final property = await ref.watch(selectedPropertyProvider.future);
  return property?.id;
});

/// [apiClientProvider] limited to the hostel the app is showing. All hostel
/// data goes through this one; watching it also makes that data reload when
/// the owner switches hostel.
final hostelClientProvider = Provider<ApiClient>((ref) {
  ref.watch(selectedPropertyIdPrefProvider);
  final container = ref.container;
  return ref.watch(apiClientProvider).forHostel(() => container.read(myFirstPropertyIdProvider.future));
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
/// any screen can call [logout]. A 401 from the API ends the session too.
class SessionController extends StateNotifier<AuthState> {
  SessionController(this._ref) : super(AuthState.checking) {
    final client = _ref.read(apiClientProvider);
    client.onUnauthorized = _endSession;
    client.onSubscriptionRequired = _onSubscriptionRequired;
    PushNotificationService.onToken = (_) => _registerDevice();
    PushNotificationService.onReceived = _refreshNotifications;
    PushNotificationService.onOpen = _openNotification;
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

  /// Opens [id] as the current hostel, from anywhere in the app. All open
  /// screens are closed first, so nothing of the previous hostel stays.
  Future<void> openHostel(String id) async {
    await _ref.read(selectedPropertyIdPrefProvider.notifier).select(id);
    clearSubscriptionBlock();
    AppRoutes.navigatorKey.currentState?.pushNamedAndRemoveUntil(AppRoutes.openingHostel, (route) => false);
  }

  /// Remembers whether [hostel] can be used now. The list of hostels always
  /// loads, also for a lapsed one, and says which of them are blocked.
  bool checkHostelAccess(Property? hostel) {
    clearSubscriptionBlock();
    if (hostel?.blockedReason == null) return true;
    subscriptionBlockedCode = hostel!.blockedReason;
    subscriptionBlockedMessage = hostel.blockedMessage ?? ApiException.fallbackFor(402);
    return false;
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
    state = AuthState.checking;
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
        _ref.invalidate(myPropertiesProvider);
        checkHostelAccess(await _ref.read(selectedPropertyProvider.future));
        state = AuthState(status: AuthStatus.authenticated, session: session);
        _registerDevice();
      } catch (e) {
        // Only a refused token signs the owner out. Anything else (no
        // connection, an error on the server) can be tried again.
        if (e is ApiException && e.isAuthError) {
          await storage.clear();
          state = AuthState.unauthenticated;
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
    // Never show the hostels of whoever was signed in before.
    _ref.invalidate(myPropertiesProvider);
    state = AuthState(status: AuthStatus.authenticated, session: session);
    _registerDevice();
  }

  /// The owner now signs in with another number. The server ended all sessions
  /// of the old one; [token] is the new one for this phone.
  Future<void> replaceToken(String token) => _ref.read(sessionStorageProvider).saveToken(token);

  /// Signs out here and on the server, so a copy of the token is of no use.
  Future<void> logout() async {
    if (state.status != AuthStatus.authenticated) return;
    final token = await _ref.read(sessionStorageProvider).readToken();
    await _endSession();
    if (token == null) return;

    final client = _ref.read(apiClientProvider);
    // The token is not stored any more, so it is sent along here.
    final options = Options(headers: {'Authorization': 'Bearer $token'});
    try {
      await client.post('/pg/auth/logout', options: options);
    } catch (_) {
      // A server without this address: at least no more notifications here.
      unawaited(client.post('/pg/device-token', data: {'token': null}, options: options).then((_) {}, onError: (_) {}));
    }
  }

  Future<void> _endSession() async {
    // Guards against a burst of concurrent 401s each re-triggering the whole
    // logout sequence.
    if (state.status != AuthStatus.authenticated) return;
    state = AuthState.unauthenticated;
    clearSubscriptionBlock();
    PushNotificationService.onSignedOut();
    await _ref.read(sessionStorageProvider).clear();

    AppRoutes.navigatorKey.currentState
        ?.pushNamedAndRemoveUntil(AppRoutes.phoneLogin, (route) => false);
  }

  /// Tells the server which phone gets this owner's notifications.
  void _registerDevice() {
    final device = PushNotificationService.currentToken;
    if (device == null || state.status != AuthStatus.authenticated) return;
    // Not worth a message: it is sent again at the next start.
    unawaited(_ref.read(apiClientProvider).post('/pg/device-token', data: {'token': device}).then((_) {}, onError: (_) {}));
  }

  void _refreshNotifications() {
    if (state.status != AuthStatus.authenticated) return;
    _ref.invalidate(notificationsProvider);
    _ref.invalidate(unreadNotificationCountProvider);
  }

  /// A tapped push. It can be about another hostel than the one on screen;
  /// that one is opened first.
  void _openNotification(Map<String, dynamic> data) {
    String? text(String key) => data[key] is String && (data[key] as String).isNotEmpty ? data[key] as String : null;
    openNotification(text('action_route'), text('action_id'), hostelId: text('property_id'));
  }

  /// Opens what a notification is about, in the hostel it is about. False when
  /// the app has no screen for it.
  bool openNotification(String? route, String? id, {String? hostelId}) {
    final hostels = _ref.read(myPropertiesProvider).valueOrNull ?? const <Property>[];
    final current = _ref.read(selectedPropertyProvider).valueOrNull?.id;
    if (hostelId != null && hostelId != current && hostels.any((h) => h.id == hostelId)) {
      PushNotificationService.openWhenHomeIsBack({'action_route': route, 'action_id': id});
      unawaited(openHostel(hostelId));
      return true;
    }
    final screen = notificationScreen(route, id);
    if (screen == null) return false;
    AppRoutes.navigatorKey.currentState?.push(HmPageRoute<void>(builder: (_) => screen, hideTabBar: true));
    return true;
  }
}

/// Managers can sign in too, but only the owner adds (and pays for) hostels.
final canAddHostelProvider = Provider<bool>((ref) {
  return ref.watch(sessionControllerProvider).session?.roles.contains('ROLE_PG_OWNER') ?? false;
});

final sessionControllerProvider = StateNotifierProvider<SessionController, AuthState>((ref) {
  return SessionController(ref);
});
