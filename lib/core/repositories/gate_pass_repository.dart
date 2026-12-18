import '../../data/models/gate_pass.dart';
import '../network/api_client.dart';

class GatePassRepository {
  GatePassRepository(this._client);

  final ApiClient _client;

  Future<List<GatePass>> list({String? status}) async {
    final body = await _client.get(
      '/pg/gate-passes',
      queryParameters: status != null ? {'status': status} : null,
    );
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => GatePass.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<GatePass> get(String id) async {
    final body = await _client.get('/pg/gate-passes/$id');
    return GatePass.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<GatePass> approve(String id, {String? remark, bool notifyWhatsapp = false}) async {
    final body = await _client.post('/pg/gate-passes/$id/approve', data: {
      'remark': remark,
      if (notifyWhatsapp) 'notify_whatsapp': true,
    });
    return GatePass.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<GatePass> reject(String id, String remark, {bool notifyWhatsapp = false}) async {
    final body = await _client.post('/pg/gate-passes/$id/reject', data: {
      'remark': remark,
      if (notifyWhatsapp) 'notify_whatsapp': true,
    });
    return GatePass.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<GatePass> checkout(String id) async {
    final body = await _client.post('/pg/gate-passes/$id/checkout');
    return GatePass.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<GatePass> checkin(String id) async {
    final body = await _client.post('/pg/gate-passes/$id/checkin');
    return GatePass.fromJson(body['data'] as Map<String, dynamic>);
  }
}
