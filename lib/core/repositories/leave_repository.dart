import '../../data/models/leave_request.dart';
import '../network/api_client.dart';

class LeaveRepository {
  LeaveRepository(this._client);

  final ApiClient _client;

  Future<List<LeaveRequest>> listStaff() async {
    final body = await _client.get('/pg/staff-leave-requests');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => LeaveRequest.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> approveStaff(String id) async {
    await _client.post('/pg/staff-leave-requests/$id/approve');
  }

  Future<void> rejectStaff(String id, String comment) async {
    await _client.post('/pg/staff-leave-requests/$id/reject', data: {'comment': comment});
  }

  Future<void> cancelStaff(String id) async {
    await _client.post('/pg/staff-leave-requests/$id/cancel');
  }

  Future<List<LeaveRequest>> listTenant() async {
    final body = await _client.get('/pg/tenant-leave-requests');
    final data = (body['data'] as List?) ?? const [];
    return data.map((e) => LeaveRequest.fromJson(e as Map<String, dynamic>, isTenant: true)).toList();
  }

  Future<void> approveTenant(String id) async {
    await _client.post('/pg/tenant-leave-requests/$id/approve');
  }

  Future<void> rejectTenant(String id, {String? reason}) async {
    await _client.post('/pg/tenant-leave-requests/$id/reject', data: {'reason': reason});
  }
}
