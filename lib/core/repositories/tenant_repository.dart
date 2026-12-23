import '../../data/models/tenant.dart';
import '../network/api_client.dart';

class TenantRepository {
  TenantRepository(this._client);

  final ApiClient _client;

  Future<List<Tenant>> list() async {
    final body = await _client.get('/pg/tenants');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => Tenant.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Tenant>> listByProperty(String propertyId) async {
    final body = await _client.get('/pg/tenants/property/$propertyId');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => Tenant.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Tenant> get(String id) async {
    final body = await _client.get('/pg/tenants/$id');
    return Tenant.fromJson(body['data'] as Map<String, dynamic>);
  }

  /// With [roomId] and [bedId] the tenant is added and given that bed in one
  /// step: if the bed was just taken, nobody is added.
  Future<Tenant> create({
    required String email,
    required String firstName,
    required String lastName,
    String? propertyId,
    String? roomId,
    String? bedId,
    String? phone,
    String? dateOfBirth,
    String? idProofType,
    String? idProofNumber,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? permanentAddress,
  }) async {
    final body = await _client.post('/pg/tenants', data: {
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'propertyId': propertyId,
      'roomId': roomId,
      'bedId': bedId,
      'phone': phone,
      'dateOfBirth': dateOfBirth,
      'idProofType': idProofType,
      'idProofNumber': idProofNumber,
      'emergencyContactName': emergencyContactName,
      'emergencyContactPhone': emergencyContactPhone,
      'permanentAddress': permanentAddress,
    });
    return Tenant.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<Tenant> update(
    String id, {
    required String email,
    required String firstName,
    required String lastName,
    String? phone,
    String? dateOfBirth,
    String? idProofType,
    String? idProofNumber,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? permanentAddress,
  }) async {
    final body = await _client.put('/pg/tenants/$id', data: {
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'phone': phone,
      'dateOfBirth': dateOfBirth,
      'idProofType': idProofType,
      'idProofNumber': idProofNumber,
      'emergencyContactName': emergencyContactName,
      'emergencyContactPhone': emergencyContactPhone,
      'permanentAddress': permanentAddress,
    });
    return Tenant.fromJson(body['data'] as Map<String, dynamic>);
  }
}
