class CapturedLocation {
  final String address;
  final double latitude;
  final double longitude;

  const CapturedLocation({
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  factory CapturedLocation.fromJson(Map<String, dynamic> json) {
    return CapturedLocation(
      address: json['address'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  @override
  String toString() {
    return 'CapturedLocation(address: $address, latitude: $latitude, longitude: $longitude)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is CapturedLocation &&
        other.address == address &&
        other.latitude == latitude &&
        other.longitude == longitude;
  }

  @override
  int get hashCode => address.hashCode ^ latitude.hashCode ^ longitude.hashCode;
}
