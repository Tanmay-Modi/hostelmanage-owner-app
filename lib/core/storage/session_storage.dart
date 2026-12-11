import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists the JWT plus the small `pgUser` payload the OTP verify endpoint
/// returns at login — unlike the tenant app's session storage, there's no
/// dedicated `GET /api/pg/me` to re-fetch this on every cold start, so it's
/// cached here and only re-synced on next login.
class SessionStorage {
  SessionStorage() : _storage = const FlutterSecureStorage();

  static const _tokenKey = 'owner_auth_token';
  static const _ownerKey = 'owner_session_json';

  final FlutterSecureStorage _storage;

  Future<void> saveToken(String token) => _storage.write(key: _tokenKey, value: token);

  Future<String?> readToken() => _storage.read(key: _tokenKey);

  Future<void> saveOwnerJson(Map<String, dynamic> owner) =>
      _storage.write(key: _ownerKey, value: jsonEncode(owner));

  Future<Map<String, dynamic>?> readOwnerJson() async {
    final raw = await _storage.read(key: _ownerKey);
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> clear() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _ownerKey);
  }
}
