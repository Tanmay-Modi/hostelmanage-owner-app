/// Mirrors `GET /api/staff/gate-passes/scan/{qrToken}` and the response of
/// the check-in/check-out actions — see StaffPortal\Controller\GatePassController.
class GatePassScanResult {
  const GatePassScanResult({
    required this.id,
    required this.tenantName,
    required this.roomNumber,
    required this.phoneNumber,
    required this.type,
    required this.typeLabel,
    required this.reason,
    required this.exitDate,
    required this.exitTime,
    required this.expectedReturnDate,
    required this.expectedReturnTime,
    required this.actualExitAt,
    required this.actualReturnAt,
    required this.status,
    required this.statusLabel,
    required this.canCheckOut,
    required this.canCheckIn,
    required this.statusMessage,
  });

  factory GatePassScanResult.fromJson(Map<String, dynamic> json) {
    return GatePassScanResult(
      id: json['id'] as String,
      tenantName: json['tenant_name'] as String? ?? '',
      roomNumber: json['room_number'] as String? ?? '',
      phoneNumber: json['phone_number'] as String?,
      type: json['type'] as String? ?? '',
      typeLabel: json['type_label'] as String? ?? '',
      reason: json['reason'] as String?,
      exitDate: json['exit_date'] as String? ?? '',
      exitTime: json['exit_time'] as String? ?? '',
      expectedReturnDate: json['expected_return_date'] as String? ?? '',
      expectedReturnTime: json['expected_return_time'] as String? ?? '',
      actualExitAt: json['actual_exit_at'] as String?,
      actualReturnAt: json['actual_return_at'] as String?,
      status: json['status'] as String? ?? '',
      statusLabel: json['status_label'] as String? ?? '',
      canCheckOut: json['can_check_out'] as bool? ?? false,
      canCheckIn: json['can_check_in'] as bool? ?? false,
      statusMessage: json['status_message'] as String? ?? '',
    );
  }

  final String id;
  final String tenantName;
  final String roomNumber;
  final String? phoneNumber;
  final String type;
  final String typeLabel;
  final String? reason;
  final String exitDate;
  final String exitTime;
  final String expectedReturnDate;
  final String expectedReturnTime;
  final String? actualExitAt;
  final String? actualReturnAt;
  final String status;
  final String statusLabel;
  final bool canCheckOut;
  final bool canCheckIn;
  final String statusMessage;
}
