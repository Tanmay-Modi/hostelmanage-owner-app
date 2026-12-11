import '../../data/models/staff.dart';
import '../network/api_client.dart';

class StaffRepository {
  StaffRepository(this._client);

  final ApiClient _client;

  Future<List<Staff>> list() async {
    final body = await _client.get('/pg/staff');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => Staff.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> create({
    required String propertyId,
    required String firstName,
    required String lastName,
    required String role,
    required double monthlySalary,
    required String joinedOn,
    String? department,
    String? phone,
    String? email,
  }) async {
    await _client.post('/pg/staff', data: {
      'propertyId': propertyId,
      'firstName': firstName,
      'lastName': lastName,
      'role': role,
      'monthlySalary': monthlySalary,
      'joinedOn': joinedOn,
      'department': department,
      'phone': phone,
      'email': email,
    });
  }

  Future<void> delete(String id) async {
    await _client.delete('/pg/staff/$id');
  }
}
