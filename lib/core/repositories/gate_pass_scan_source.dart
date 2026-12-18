import '../../data/models/gate_pass_scan_result.dart';

/// Common shape for scanning/checking-out/checking-in a gate pass QR code —
/// implemented once for a signed-in Staff member ([GatePassScanRepository],
/// against `/api/staff/gate-passes/*` — whatever their actual role, caretaker/
/// cook/security/etc.) and once for the owner's own session
/// ([OwnerGatePassScanRepository], against `/api/pg/gate-passes/*`), so the
/// scanner and result screens work identically regardless of which account
/// is doing the scanning.
abstract class GatePassScanSource {
  Future<GatePassScanResult> scan(String qrToken);
  Future<GatePassScanResult> checkOut(String id);
  Future<GatePassScanResult> checkIn(String id);
}
