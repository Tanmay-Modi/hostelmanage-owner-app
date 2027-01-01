/// Money that arrived for a bill on one day: all of it, or one of several parts.
class PaymentReceipt {
  const PaymentReceipt({required this.amount, this.depositAmount = 0, this.receivedOn, this.paymentMethod});

  factory PaymentReceipt.fromJson(Map<String, dynamic> json) => PaymentReceipt(
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        depositAmount: (json['deposit_amount'] as num?)?.toDouble() ?? 0,
        receivedOn: json['received_on'] as String?,
        paymentMethod: json['payment_method'] as String?,
      );

  final double amount;

  /// The security deposit inside [amount].
  final double depositAmount;
  final String? receivedOn;
  final String? paymentMethod;

  /// [amount] without the deposit, which stays the tenant's money.
  double get income => amount - depositAmount;
}

/// What the hostel gets of money a tenant paid with Razorpay.
class OnlinePart {
  const OnlinePart({required this.amount, required this.testMode, this.fees, this.commission, this.ownerShare, required this.statusLabel});

  factory OnlinePart.fromJson(Map<String, dynamic> json) => OnlinePart(
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        testMode: json['test_mode'] == true,
        fees: (json['fees'] as num?)?.toDouble(),
        commission: (json['commission'] as num?)?.toDouble(),
        ownerShare: (json['owner_share'] as num?)?.toDouble(),
        statusLabel: json['status_label'] as String? ?? '',
      );

  final double amount;

  /// Paid with Razorpay's test keys: no real money.
  final bool testMode;
  final double? fees;
  final double? commission;
  final double? ownerShare;
  final String statusLabel;
}

class Payment {
  const Payment({
    required this.id,
    required this.tenantName,
    required this.roomNumber,
    required this.amount,
    this.rentAmount,
    this.depositAmount = 0,
    double? receivedAmount,
    required this.dueDate,
    required this.paidAt,
    required this.status,
    required this.statusLabel,
    required this.paymentMethod,
    required this.billingPeriod,
    this.receipts = const [],
    this.tenantId,
    this.bookingId,
    this.canUndo = false,
    this.canBeRefunded = false,
    this.notes,
    this.onlineParts = const [],
  }) : receivedAmount = receivedAmount ?? (status == 'paid' ? amount : 0);

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'] as String,
      tenantName: json['tenant_name'] as String? ?? '',
      roomNumber: json['room_number'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      rentAmount: (json['rent_amount'] as num?)?.toDouble(),
      depositAmount: (json['deposit_amount'] as num?)?.toDouble() ?? 0,
      receivedAmount: (json['received_amount'] as num?)?.toDouble(),
      dueDate: json['due_date'] as String? ?? '',
      paidAt: json['paid_at'] as String?,
      status: json['status'] as String? ?? '',
      statusLabel: json['status_label'] as String? ?? '',
      paymentMethod: json['payment_method'] as String?,
      billingPeriod: json['billing_period'] as String?,
      tenantId: json['tenant_id'] as String?,
      bookingId: json['booking_id'] as String?,
      canUndo: json['can_undo'] as bool? ?? false,
      canBeRefunded: json['can_be_refunded'] as bool? ?? false,
      notes: json['notes'] as String?,
      onlineParts: [
        for (final o in json['online_payments'] as List? ?? const []) OnlinePart.fromJson(o as Map<String, dynamic>),
      ],
      receipts: [
        for (final r in json['receipts'] as List? ?? const []) PaymentReceipt.fromJson(r as Map<String, dynamic>),
      ],
    );
  }

  final String id;

  /// Null only from an older server.
  final String? tenantId;
  final String? bookingId;

  /// The last money recorded for it can be taken back (typed by mistake).
  final bool canUndo;

  /// Money the owner has to give back, because the booking was cancelled.
  final bool canBeRefunded;
  final String? notes;

  /// The money that came in through Razorpay, newest first.
  final List<OnlinePart> onlineParts;
  final String tenantName;
  final String roomNumber;

  /// Everything the tenant paid or owes: rent, charges and any deposit.
  final double amount;

  /// The rent inside [amount]; null when the server doesn't send it.
  final double? rentAmount;

  /// The security deposit inside [amount]; 0 when the server doesn't send it.
  final double depositAmount;

  /// What the tenant paid of [amount] so far: a bill can be paid in parts. A
  /// server that doesn't send it only knows paid and not paid.
  final double receivedAmount;
  final String dueDate;
  final String? paidAt;
  final String status;
  final String statusLabel;
  final String? paymentMethod;
  final String? billingPeriod;

  /// What [receivedAmount] is made of. Empty when nothing arrived, and when the
  /// server doesn't send it: see `receiptsOf()`.
  final List<PaymentReceipt> receipts;

  /// [amount] without the deposit, which stays the tenant's money.
  double get income => amount - depositAmount;
}
