class CalendarEvent {
  const CalendarEvent({
    required this.date,
    required this.type,
    required this.label,
    required this.status,
    this.sublabel,
    this.time,
  });

  factory CalendarEvent.fromJson(Map<String, dynamic> json) {
    return CalendarEvent(
      date: json['date'] as String? ?? '',
      type: json['type'] as String? ?? '',
      label: json['label'] as String? ?? '',
      status: json['status'] as String? ?? '',
      sublabel: json['sublabel'] as String?,
      time: json['time'] as String?,
    );
  }

  final String date;
  final String type;
  final String label;
  final String status;
  final String? sublabel;
  final String? time;
}
