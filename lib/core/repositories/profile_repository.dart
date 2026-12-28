import '../../data/models/owner_profile.dart';
import '../network/api_client.dart';

class ProfileRepository {
  ProfileRepository(this._client);

  final ApiClient _client;

  Future<OwnerProfile> get() async {
    final body = await _client.get('/pg/profile');
    return OwnerProfile.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<OwnerProfile> update({required String firstName, required String lastName}) async {
    final body = await _client.put('/pg/profile', data: {
      'firstName': firstName,
      'lastName': lastName,
    });
    return OwnerProfile.fromJson(body['data'] as Map<String, dynamic>);
  }

  /// Sends a code to the number the owner wants to sign in with from now on.
  Future<void> requestPhoneCode(String phone, {required String channel}) async {
    await _client.post('/pg/profile/phone/request-otp', data: {'phone': phone, 'channel': channel});
  }

  /// Changes the number. Returns the new sign-in token: the old one has ended.
  Future<String> confirmPhone(String phone, String code, {required String channel}) async {
    final body = await _client.post('/pg/profile/phone/verify', data: {'phone': phone, 'otp_code': code, 'channel': channel});
    return (body['data'] as Map<String, dynamic>)['token'] as String;
  }
}
