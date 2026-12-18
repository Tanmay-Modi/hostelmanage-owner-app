import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists the Staff JWT plus the small `staff` payload the OTP verify
/// endpoint returns — a completely separate store from [SessionStorage]
/// (owner mode), since a device can only be logged in as one or the other
/// at a time, never both.
class StaffSessionStorage {
  StaffSessionStorage() : _storage = const FlutterSecureStorage();

  static const _tokenKey = 'staff_auth_token';
  static const _staffKey = 'staff_session_json';

  final FlutterSecureStorage _storage;

  Future<void> saveToken(String token) => _storage.write(key: _tokenKey, value: token);

  Future<String?> readToken() => _storage.read(key: _tokenKey);

  Future<void> saveStaffJson(Map<String, dynamic> staff) =>
      _storage.write(key: _staffKey, value: jsonEncode(staff));

  Future<Map<String, dynamic>?> readStaffJson() async {
    final raw = await _storage.read(key: _staffKey);
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> clear() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _staffKey);
  }
}
