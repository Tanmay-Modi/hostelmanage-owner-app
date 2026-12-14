import '../../data/models/gate_pass_scan_result.dart';
import '../network/api_client.dart';
import 'gate_pass_scan_source.dart';

/// Talks to `/api/staff/gate-passes/*` — scanning a tenant's gate-pass QR
/// code and checking it out/in. See StaffPortal\Controller\GatePassController
/// — `canCheckOut`/`canCheckIn`/`statusMessage` on the result tell the
/// scanner screen exactly what action (if any) is valid right now, so this
/// client never has to re-implement the pass's status state machine itself.
class GatePassScanRepository implements GatePassScanSource {
  GatePassScanRepository(this._client);

  final ApiClient _client;

  @override
  Future<GatePassScanResult> scan(String qrToken) async {
    final body = await _client.get('/staff/gate-passes/scan/$qrToken');
    return GatePassScanResult.fromJson(body['data'] as Map<String, dynamic>);
  }

  @override
  Future<GatePassScanResult> checkOut(String id) async {
    final body = await _client.post('/staff/gate-passes/$id/check-out');
    return GatePassScanResult.fromJson(body['data'] as Map<String, dynamic>);
  }

  @override
  Future<GatePassScanResult> checkIn(String id) async {
    final body = await _client.post('/staff/gate-passes/$id/check-in');
    return GatePassScanResult.fromJson(body['data'] as Map<String, dynamic>);
  }
}
