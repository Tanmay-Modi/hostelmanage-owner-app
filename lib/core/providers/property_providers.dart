import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const _activePropertyKey = 'owner_active_property_id';

/// The owner's explicitly chosen "current" property (the Hostels screen's
/// "Switch to this hostel" action) — `null` means "no explicit choice yet,
/// use the first property returned by the API" (see [activePropertyIdProvider]).
/// Persisted so the choice survives app restarts.
class ActivePropertyController extends StateNotifier<String?> {
  ActivePropertyController() : super(null) {
    _restore();
  }

  final _storage = const FlutterSecureStorage();

  Future<void> _restore() async {
    state = await _storage.read(key: _activePropertyKey);
  }

  Future<void> setActiveProperty(String propertyId) async {
    state = propertyId;
    await _storage.write(key: _activePropertyKey, value: propertyId);
  }
}

final activePropertyControllerProvider = StateNotifierProvider<ActivePropertyController, String?>((ref) {
  return ActivePropertyController();
});
