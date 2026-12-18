import 'package:dio/dio.dart';

import '../../data/models/staff_session.dart';
import '../network/api_client.dart';

/// Phone + OTP login against `/api/staff/auth/otp` — a Staff entity (HR
/// record, not a PgUser) signing in to Staff mode on this same app.
/// `StaffPortal\Controller\AuthController` reads these via Symfony's
/// `$request->request->get(...)` (the form-data POST bag), not a JSON body —
/// [ApiClient]'s default `BaseOptions.contentType` is `application/json`, so
/// every call here must explicitly override it to form-urlencoded, same as
/// [OtpAuthRepository] for the owner's own OTP login.
class StaffAuthRepository {
  StaffAuthRepository(this._client);

  final ApiClient _client;

  static final _formOptions = Options(contentType: Headers.formUrlEncodedContentType);

  Future<void> requestOtp(String phone) async {
    await _client.post('/staff/auth/otp/request', data: {'phone': phone}, options: _formOptions);
  }

  /// Returns the JWT and the signed-in staff member's profile.
  Future<(String token, StaffSession session)> verifyOtp(String phone, String otpCode) async {
    final body = await _client.post(
      '/staff/auth/otp/verify',
      data: {'phone': phone, 'otp_code': otpCode},
      options: _formOptions,
    );

    final data = body['data'] as Map<String, dynamic>;
    final token = data['token'] as String;
    final session = StaffSession.fromJson(data['staff'] as Map<String, dynamic>);

    return (token, session);
  }
}
