import '../../core/l10n/l10n.dart';

/// What tenants of the hostel paid online this month.
class OnlinePaymentsMonth {
  const OnlinePaymentsMonth({required this.testMode, required this.count, required this.paid, required this.deductions, required this.ownerShare, required this.waiting});

  factory OnlinePaymentsMonth.fromJson(Map<String, dynamic> json) => OnlinePaymentsMonth(
        testMode: json['test_mode'] == true,
        count: (json['count'] as num?)?.toInt() ?? 0,
        paid: (json['paid'] as num?)?.toDouble() ?? 0,
        deductions: (json['deductions'] as num?)?.toDouble() ?? 0,
        ownerShare: (json['owner_share'] as num?)?.toDouble() ?? 0,
        waiting: (json['waiting'] as num?)?.toDouble() ?? 0,
      );

  final bool testMode;
  final int count;
  final double paid;

  /// Razorpay's fees and the platform's commission.
  final double deductions;
  final double ownerShare;

  /// The part of [ownerShare] that is not sent to the bank yet.
  final double waiting;
}

/// Mirrors `GET /api/pg/settings/online-payments`: whether tenants of this
/// hostel can pay online, and the bank account its share goes to. The owner
/// gives that account once, for all their hostels.
class OnlinePaymentSettings {
  const OnlinePaymentSettings({
    required this.enabled,
    this.invite = false,
    this.thisMonth,
    required this.available,
    required this.testMode,
    required this.statusLabel,
    this.statusNote,
    required this.connected,
    required this.canCheckStatus,
    this.bankLastDigits,
    required this.platformName,
    required this.commissionPercent,
    required this.hostelCount,
    required this.onlyThisHostel,
    this.ownWaiting,
    required this.businessTypes,
    required this.suggested,
  });

  factory OnlinePaymentSettings.fromJson(Map<String, dynamic> json) => OnlinePaymentSettings(
        enabled: json['enabled'] == true,
        invite: json['invite'] == true,
        thisMonth: json['this_month'] is Map ? OnlinePaymentsMonth.fromJson((json['this_month'] as Map).cast<String, dynamic>()) : null,
        available: json['available'] == true,
        testMode: json['test_mode'] == true,
        statusLabel: json['status_label'] as String? ?? '',
        statusNote: json['status_note'] as String?,
        connected: json['connected'] == true,
        canCheckStatus: json['can_check_status'] == true,
        bankLastDigits: json['bank_last_digits'] as String?,
        platformName: json['platform_name'] as String? ?? tr('The platform'),
        commissionPercent: (json['commission_percent'] as num?)?.toDouble() ?? 0,
        hostelCount: (json['hostel_count'] as num?)?.toInt() ?? 1,
        onlyThisHostel: json['only_this_hostel'] == true,
        ownWaiting: switch (json['own_waiting']) {
          final Map own => (label: own['status_label'] as String? ?? '', note: own['status_note'] as String?),
          _ => null,
        },
        businessTypes: {
          for (final t in json['business_types'] as List? ?? const []) (t as Map)['value'] as String: t['label'] as String,
        },
        suggested: (json['suggested'] as Map?)?.map((k, v) => MapEntry(k.toString(), v?.toString() ?? '')) ?? const {},
      );

  final bool enabled;

  /// The owner has not set it up yet, so Home asks for it.
  final bool invite;

  /// Null while the hostel does not take online payments.
  final OnlinePaymentsMonth? thisMonth;

  /// The platform has a Razorpay account.
  final bool available;

  /// Test keys: no real money moves.
  final bool testMode;
  final String statusLabel;

  /// What Razorpay still wants to know.
  final String? statusNote;
  final bool connected;
  final bool canCheckStatus;
  final String? bankLastDigits;
  final String platformName;
  final double commissionPercent;
  final int hostelCount;

  /// The connected account is not the one of all hostels.
  final bool onlyThisHostel;

  /// Another account for this hostel that Razorpay has not approved yet.
  final ({String label, String? note})? ownWaiting;

  /// Razorpay's value => our label.
  final Map<String, String> businessTypes;

  /// What the form starts with, and the last digits of the saved bank account as `saved_digits`.
  final Map<String, String> suggested;
}
