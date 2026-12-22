import 'package:dio/dio.dart';

import '../../data/models/owner_session.dart';
import '../network/api_client.dart';

/// Phone + OTP login against `/api/pg/auth/otp` — the only PG owner login
/// method (there is no email/password login for `PgUser`; that's reserved
/// for `AdminUser` at `/api/admin/auth/login`).
///
/// Sent form-urlencoded (overriding [ApiClient]'s JSON default) on purpose.
/// Older server builds of `OtpAuthController` read only the form-data POST
/// bag, so a JSON body arrived empty and failed with "No account found for
/// this mobile number." Current builds accept JSON too (`RequestInput`), but
/// form data works against both, so app releases don't depend on when the
/// server is deployed. Keep it form-urlencoded.
class OtpAuthRepository {
  OtpAuthRepository(this._client);

  final ApiClient _client;

  static final _formOptions = Options(contentType: Headers.formUrlEncodedContentType);

  /// [channel] is 'whatsapp' or 'sms' — see OwnerOtpService::CHANNEL_* on the backend.
  Future<void> requestOtp(String phone, {String channel = 'whatsapp'}) async {
    await _client.post('/pg/auth/otp/request', data: {'phone': phone, 'channel': channel}, options: _formOptions);
  }

  /// Returns the JWT and the logged-in owner's profile.
  Future<(String token, OwnerSession session)> verifyOtp(String phone, String otpCode, {String channel = 'whatsapp'}) async {
    final body = await _client.post(
      '/pg/auth/otp/verify',
      data: {'phone': phone, 'otp_code': otpCode, 'channel': channel},
      options: _formOptions,
    );

    final data = body['data'] as Map<String, dynamic>;
    final token = data['token'] as String;
    final session = OwnerSession.fromJson(data['pgUser'] as Map<String, dynamic>);

    return (token, session);
  }

  /// Public hostel categories for the registration form's picker.
  Future<List<HostelCategoryOption>> fetchCategories() async {
    final body = await _client.get('/pg/auth/register/categories');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => HostelCategoryOption.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Simplified single-screen owner self-registration. Creates the account
  /// and hostel; the phone is not yet verified — the caller must follow up
  /// with [requestOtp] + the OTP verify screen to actually log in.
  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String hostelName,
    required String categoryId,
    required String address,
    required String city,
    required String state,
    required String pincode,
  }) async {
    await _client.post('/pg/auth/register', data: {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'hostelName': hostelName,
      'categoryId': categoryId,
      'address': address,
      'city': city,
      'state': state,
      'pincode': pincode,
    });
  }
}

class HostelCategoryOption {
  const HostelCategoryOption({required this.id, required this.name});

  factory HostelCategoryOption.fromJson(Map<String, dynamic> json) {
    return HostelCategoryOption(id: json['id']?.toString() ?? '', name: json['name']?.toString() ?? '');
  }

  final String id;
  final String name;
}
