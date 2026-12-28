/// The money still open between the owner and a tenant who leaves.
class StaySettlement {
  const StaySettlement({
    required this.bookingId,
    this.tenantId = '',
    required this.tenantName,
    required this.roomNumber,
    required this.status,
    required this.leavesOn,
    required this.owed,
    required this.held,
    required this.fromDeposit,
    required this.toReturn,
    required this.stillOwed,
    required this.isOpen,
    this.scheduled = false,
    this.paymentsToCheck = 0,
    this.noDepositRecorded = false,
    this.monthWithoutBill,
    this.acNotBilled = 0,
    this.bills = const [],
  });

  factory StaySettlement.fromJson(Map<String, dynamic> json) {
    double money(String key) => (json[key] as num?)?.toDouble() ?? 0;
    return StaySettlement(
      bookingId: json['booking_id'] as String,
      tenantId: json['tenant_id'] as String? ?? '',
      tenantName: json['tenant_name'] as String? ?? '',
      roomNumber: json['room_number'] as String? ?? '',
      status: json['status'] as String? ?? '',
      leavesOn: json['leaves_on'] as String? ?? '',
      owed: money('owed'),
      held: money('held'),
      fromDeposit: money('from_deposit'),
      toReturn: money('to_return'),
      stillOwed: money('still_owed'),
      isOpen: json['is_open'] as bool? ?? false,
      scheduled: json['scheduled'] as bool? ?? false,
      paymentsToCheck: (json['payments_to_check'] as num?)?.toInt() ?? 0,
      noDepositRecorded: json['no_deposit_recorded'] as bool? ?? false,
      monthWithoutBill: json['month_without_bill'] as String?,
      acNotBilled: (json['ac_not_billed'] as num?)?.toInt() ?? 0,
      bills: [
        for (final b in json['bills'] as List? ?? const [])
          (
            period: (b as Map<String, dynamic>)['billing_period'] as String?,
            dueDate: b['due_date'] as String? ?? '',
            balance: (b['balance_amount'] as num?)?.toDouble() ?? 0,
          ),
      ],
    );
  }

  final String bookingId;
  final String tenantId;
  final String tenantName;
  final String roomNumber;
  final String status;
  final String leavesOn;

  /// Unpaid bills, and the deposit that is still held.
  final double owed, held;

  /// The deposit pays the bills first; what is left of it goes back, or what
  /// is left of the bills stays unpaid.
  final double fromDeposit, toReturn, stillOwed;
  final bool isOpen;

  /// The move-out is confirmed for a later day.
  final bool scheduled;
  final int paymentsToCheck;
  final bool noDepositRecorded;

  /// `YYYY-MM` when the month of leaving has no bill yet.
  final String? monthWithoutBill;
  final int acNotBilled;
  final List<({String? period, String dueDate, double balance})> bills;

  bool get livesHere => status == 'active';
}
