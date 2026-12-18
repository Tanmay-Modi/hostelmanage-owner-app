import '../../data/models/gate_pass_scan_result.dart';
import '../network/api_client.dart';
import 'gate_pass_scan_source.dart';

/// Talks to `/api/pg/gate-passes/*` — the owner's own account scanning a
/// gate pass directly, for properties with no separate Staff account set
/// up. Same [GatePassScanSource] shape as [GatePassScanRepository] (Staff
/// mode), different base path and route names (`checkout`/`checkin`, no
/// hyphen, matching PgManagement\Controller\GatePassController rather than
/// StaffPortal's).
class OwnerGatePassScanRepository implements GatePassScanSource {
  OwnerGatePassScanRepository(this._client);

  final ApiClient _client;

  @override
  Future<GatePassScanResult> scan(String qrToken) async {
    final body = await _client.get('/pg/gate-passes/verify/$qrToken');
    return GatePassScanResult.fromJson(body['data'] as Map<String, dynamic>);
  }

  @override
  Future<GatePassScanResult> checkOut(String id) async {
    final body = await _client.post('/pg/gate-passes/$id/checkout');
    return GatePassScanResult.fromJson(body['data'] as Map<String, dynamic>);
  }

  @override
  Future<GatePassScanResult> checkIn(String id) async {
    final body = await _client.post('/pg/gate-passes/$id/checkin');
    return GatePassScanResult.fromJson(body['data'] as Map<String, dynamic>);
  }
}
