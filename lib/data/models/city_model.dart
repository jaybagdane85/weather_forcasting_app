class CityModel {
  const CityModel({
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
    this.state,
  });

  final String name;
  final String country;
  final double latitude;
  final double longitude;
  final String? state;

  factory CityModel.fromJson(Map<String, dynamic> json) => CityModel(
    name: json['name'] as String? ?? '',
    country: json['country'] as String? ?? '',
    latitude: (json['lat'] as num).toDouble(),
    longitude: (json['lon'] as num).toDouble(),
    state: json['state'] as String?,
  );

  String get label => [
    name,
    if (state?.isNotEmpty == true) state!,
    country,
  ].where((part) => part.isNotEmpty).join(', ');

  Map<String, dynamic> toJson() => {
    'name': name,
    'country': country,
    'lat': latitude,
    'lon': longitude,
    'state': state,
  };
}
