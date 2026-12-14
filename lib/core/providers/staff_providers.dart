import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routes.dart';
import '../../data/models/staff_session.dart';
import '../network/api_client.dart';
import '../repositories/gate_pass_scan_repository.dart';
import '../repositories/staff_auth_repository.dart';
import '../storage/staff_session_storage.dart';

final staffSessionStorageProvider = Provider<StaffSessionStorage>((ref) => StaffSessionStorage());

/// A separate [ApiClient] instance keyed to the Staff token, independent of
/// the owner app's own `apiClientProvider` — a device is signed in as either
/// the owner or a Staff member, never both, but keeping the clients (and
/// their `onUnauthorized` handlers) fully separate avoids one mode's 401
/// ever signing the other mode out.
final staffApiClientProvider = Provider<ApiClient>((ref) {
  final storage = ref.watch(staffSessionStorageProvider);
  return ApiClient(tokenProvider: storage.readToken);
});

final staffAuthRepositoryProvider =
    Provider<StaffAuthRepository>((ref) => StaffAuthRepository(ref.watch(staffApiClientProvider)));

final gatePassScanRepositoryProvider =
    Provider<GatePassScanRepository>((ref) => GatePassScanRepository(ref.watch(staffApiClientProvider)));

enum StaffAuthStatus { checking, unauthenticated, authenticated }

class StaffAuthState {
  const StaffAuthState({required this.status, this.session});

  final StaffAuthStatus status;
  final StaffSession? session;

  static const checking = StaffAuthState(status: StaffAuthStatus.checking);
  static const unauthenticated = StaffAuthState(status: StaffAuthStatus.unauthenticated);
}

/// Staff-mode session state — deliberately much simpler than the
/// owner's own [SessionController]: there's no dedicated "am I still valid"
/// bootstrap call to make (no `/api/staff/me`), so a stored token+profile is
/// trusted at cold start and only invalidated reactively, by a real 401 on
/// the next scan/check-in/check-out call (see [staffApiClientProvider]'s
/// `onUnauthorized`).
class StaffSessionController extends StateNotifier<StaffAuthState> {
  StaffSessionController(this._ref) : super(StaffAuthState.checking) {
    _ref.read(staffApiClientProvider).onUnauthorized = logout;
    _bootstrap();
  }

  final Ref _ref;

  Future<void> _bootstrap() async {
    final storage = _ref.read(staffSessionStorageProvider);
    final token = await storage.readToken();
    final cachedStaff = await storage.readStaffJson();
    if (token == null || cachedStaff == null) {
      state = StaffAuthState.unauthenticated;
      return;
    }

    state = StaffAuthState(status: StaffAuthStatus.authenticated, session: StaffSession.fromJson(cachedStaff));
  }

  Future<void> setAuthenticated(String token, StaffSession session) async {
    final storage = _ref.read(staffSessionStorageProvider);
    await storage.saveToken(token);
    await storage.saveStaffJson(session.toJson());
    state = StaffAuthState(status: StaffAuthStatus.authenticated, session: session);
  }

  Future<void> logout() async {
    if (state.status != StaffAuthStatus.authenticated) return;
    state = StaffAuthState.unauthenticated;
    await _ref.read(staffSessionStorageProvider).clear();

    AppRoutes.navigatorKey.currentState
        ?.pushNamedAndRemoveUntil(AppRoutes.staffLogin, (route) => false);
  }
}

final staffSessionControllerProvider = StateNotifierProvider<StaffSessionController, StaffAuthState>((ref) {
  return StaffSessionController(ref);
});

/// Whether a Staff token is already stored — checked once at app boot
/// (see [SplashScreen]) to decide whether to land in Staff mode instead
/// of the normal owner flow, without engaging the owner
/// [sessionControllerProvider] at all.
final staffTokenPresentProvider = FutureProvider<bool>((ref) async {
  final token = await ref.watch(staffSessionStorageProvider).readToken();
  return token != null;
});
