import '../../core/l10n/l10n.dart';

class Property {
  const Property({
    required this.id,
    required this.name,
    required this.city,
    required this.state,
    required this.status,
    required this.totalRooms,
    required this.availableRooms,
    this.totalBeds,
    this.occupiedBeds,
    this.freeBeds,
    this.createdAt,
    this.isCurrent = false,
    this.blockedReason,
    this.blockedMessage,
  });

  factory Property.fromJson(Map<String, dynamic> json) {
    return Property(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      city: json['city'] as String? ?? '',
      state: json['state'] as String? ?? '',
      status: json['status'] as String? ?? '',
      totalRooms: (json['total_rooms'] as num?)?.toInt() ?? 0,
      availableRooms: (json['available_rooms'] as num?)?.toInt() ?? 0,
      totalBeds: (json['total_beds'] as num?)?.toInt(),
      occupiedBeds: (json['occupied_beds'] as num?)?.toInt(),
      freeBeds: (json['free_beds'] as num?)?.toInt(),
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
      isCurrent: json['is_current'] as bool? ?? false,
      blockedReason: json['blocked_reason'] as String?,
      blockedMessage: json['blocked_message'] as String?,
    );
  }

  final String id;
  final String name;
  final String city;
  final String state;
  final String status;
  final int totalRooms;
  final int availableRooms;

  /// Null from a server that does not count beds yet.
  final int? totalBeds, occupiedBeds, freeBeds;

  /// `7/12 beds filled`; by rooms when the server does not count beds. Null
  /// while the hostel has none.
  String? get filledText => totalBeds != null
      ? (totalBeds! > 0 ? tr('{0}/{1} beds filled', [occupiedBeds, totalBeds]) : null)
      : (totalRooms > 0 ? tr('{0}/{1} rooms filled', [totalRooms - availableRooms, totalRooms]) : null);
  final DateTime? createdAt;

  /// The hostel the owner last used on the website.
  final bool isCurrent;

  /// Why this hostel can't be used now (e.g. `TRIAL_EXPIRED`), with the
  /// server's text for it; null while its plan is active.
  final String? blockedReason;
  final String? blockedMessage;
}
