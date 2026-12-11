class AcMeter {
  const AcMeter({
    required this.id,
    required this.meterCode,
    required this.roomNumber,
    required this.previousReading,
    required this.currentReading,
    required this.unitsConsumed,
    required this.ratePerUnit,
    required this.totalAmount,
    required this.readingDate,
    required this.status,
    this.roomId,
  });

  factory AcMeter.fromJson(Map<String, dynamic> json) {
    return AcMeter(
      id: json['id'] as String,
      meterCode: json['meter_code'] as String? ?? '',
      roomId: json['room_id'] as String?,
      roomNumber: json['room_number'] as String? ?? '',
      previousReading: (json['previous_reading'] as num?)?.toDouble() ?? 0,
      currentReading: (json['current_reading'] as num?)?.toDouble() ?? 0,
      unitsConsumed: (json['units_consumed'] as num?)?.toDouble() ?? 0,
      ratePerUnit: (json['rate_per_unit'] as num?)?.toDouble() ?? 0,
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0,
      readingDate: json['reading_date'] as String? ?? '',
      status: json['status'] as String? ?? '',
    );
  }

  final String id;
  final String meterCode;
  final String? roomId;
  final String roomNumber;
  final double previousReading;
  final double currentReading;
  final double unitsConsumed;
  final double ratePerUnit;
  final double totalAmount;
  final String readingDate;
  final String status;
}
