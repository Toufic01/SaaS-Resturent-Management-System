class CustomGeoPoint {
  double latitude;
  double longitude;

  CustomGeoPoint({required this.latitude, required this.longitude});

  factory CustomGeoPoint.fromJson(Map<String, dynamic> json) {
    return CustomGeoPoint(
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['longitude'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
