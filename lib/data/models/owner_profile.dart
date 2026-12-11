class ProfileProperty {
  const ProfileProperty({
    required this.id,
    required this.name,
    this.address,
    this.city,
    this.state,
    this.pincode,
  });

  factory ProfileProperty.fromJson(Map<String, dynamic> json) => ProfileProperty(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        address: json['address'] as String?,
        city: json['city'] as String?,
        state: json['state'] as String?,
        pincode: json['pincode'] as String?,
      );

  final String id;
  final String name;
  final String? address;
  final String? city;
  final String? state;
  final String? pincode;
}

class OwnerProfile {
  const OwnerProfile({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.property,
  });

  factory OwnerProfile.fromJson(Map<String, dynamic> json) {
    return OwnerProfile(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String?,
      property: json['property'] != null ? ProfileProperty.fromJson(json['property'] as Map<String, dynamic>) : null,
    );
  }

  final String id;
  final String name;
  final String email;
  final String? phone;
  final ProfileProperty? property;
}
