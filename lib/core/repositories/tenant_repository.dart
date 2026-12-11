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

  Future<Tenant> get(String id) async {
    final body = await _client.get('/pg/tenants/$id');
    return Tenant.fromJson(body['data'] as Map<String, dynamic>);
  }
}
