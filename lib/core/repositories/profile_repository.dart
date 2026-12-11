import '../../data/models/owner_profile.dart';
import '../network/api_client.dart';

class ProfileRepository {
  ProfileRepository(this._client);

  final ApiClient _client;

  Future<OwnerProfile> get() async {
    final body = await _client.get('/pg/profile');
    return OwnerProfile.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<OwnerProfile> update({required String firstName, required String lastName, String? phone}) async {
    final body = await _client.put('/pg/profile', data: {
      'firstName': firstName,
      'lastName': lastName,
      'phone': phone,
    });
    return OwnerProfile.fromJson(body['data'] as Map<String, dynamic>);
  }
}
