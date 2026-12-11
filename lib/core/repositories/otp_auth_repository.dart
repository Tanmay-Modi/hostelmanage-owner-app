import 'package:dio/dio.dart';

import '../../data/models/owner_session.dart';
import '../network/api_client.dart';

/// Phone + OTP login against `/api/pg/auth/otp` — the only PG owner login
/// method (there is no email/password login for `PgUser`; that's reserved
/// for `AdminUser` at `/api/admin/auth/login`).
///
/// `OtpAuthController` reads these via Symfony's `$request->request->get(...)`
/// (the form-data POST bag), not a JSON body — [ApiClient]'s default
/// `BaseOptions.contentType` is `application/json`, so every call here must
/// explicitly override it to form-urlencoded or the fields arrive empty
/// server-side with no client-visible error.
class OtpAuthRepository {
  OtpAuthRepository(this._client);

  final ApiClient _client;

  static final _formOptions = Options(contentType: Headers.formUrlEncodedContentType);

  Future<void> requestOtp(String phone) async {
    await _client.post('/pg/auth/otp/request', data: {'phone': phone}, options: _formOptions);
  }

  /// Returns the JWT and the logged-in owner's profile.
  Future<(String token, OwnerSession session)> verifyOtp(String phone, String otpCode) async {
    final body = await _client.post(
      '/pg/auth/otp/verify',
      data: {'phone': phone, 'otp_code': otpCode},
      options: _formOptions,
    );

    final data = body['data'] as Map<String, dynamic>;
    final token = data['token'] as String;
    final session = OwnerSession.fromJson(data['pgUser'] as Map<String, dynamic>);

    return (token, session);
  }
}
