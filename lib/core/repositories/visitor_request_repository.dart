import '../../data/models/visitor_request.dart';
import '../network/api_client.dart';

class VisitorRequestRepository {
  VisitorRequestRepository(this._client);

  final ApiClient _client;

  Future<List<VisitorRequest>> list() async {
    final body = await _client.get('/pg/visitor-requests');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => VisitorRequest.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<VisitorRequest> get(String id) async {
    final body = await _client.get('/pg/visitor-requests/$id');
    return VisitorRequest.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<VisitorRequest> approve(String id, {String? remark}) async {
    final body = await _client.post('/pg/visitor-requests/$id/approve', data: {'remark': remark});
    return VisitorRequest.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<VisitorRequest> reject(String id, String remark) async {
    final body = await _client.post('/pg/visitor-requests/$id/reject', data: {'remark': remark});
    return VisitorRequest.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<VisitorRequest> checkin(String id) async {
    final body = await _client.post('/pg/visitor-requests/$id/checkin');
    return VisitorRequest.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<VisitorRequest> checkout(String id) async {
    final body = await _client.post('/pg/visitor-requests/$id/checkout');
    return VisitorRequest.fromJson(body['data'] as Map<String, dynamic>);
  }
}
