class CurrentWeatherModel {
  const CurrentWeatherModel({
    required this.city,
    required this.country,
    required this.temperature,
    required this.feelsLike,
    required this.minTemperature,
    required this.maxTemperature,
    required this.humidity,
    required this.pressure,
    required this.windSpeed,
    required this.visibility,
    required this.description,
    required this.iconCode,
    required this.conditionId,
    required this.sunrise,
    required this.sunset,
    required this.timezoneOffset,
    required this.updatedAt,
    required this.latitude,
    required this.longitude,
  });

  final String city;
  final String country;
  final double temperature;
  final double feelsLike;
  final double minTemperature;
  final double maxTemperature;
  final int humidity;
  final int pressure;
  final double windSpeed;
  final double visibility;
  final String description;
  final String iconCode;
  final int conditionId;
  final DateTime sunrise;
  final DateTime sunset;
  final int timezoneOffset;
  final DateTime updatedAt;
  final double latitude;
  final double longitude;

  CurrentWeatherModel copyWith({String? city, String? country}) =>
      CurrentWeatherModel(
        city: city ?? this.city,
        country: country ?? this.country,
        temperature: temperature,
        feelsLike: feelsLike,
        minTemperature: minTemperature,
        maxTemperature: maxTemperature,
        humidity: humidity,
        pressure: pressure,
        windSpeed: windSpeed,
        visibility: visibility,
        description: description,
        iconCode: iconCode,
        conditionId: conditionId,
        sunrise: sunrise,
        sunset: sunset,
        timezoneOffset: timezoneOffset,
        updatedAt: updatedAt,
        latitude: latitude,
        longitude: longitude,
      );

  factory CurrentWeatherModel.fromJson(Map<String, dynamic> json) {
    final main = json['main'] as Map<String, dynamic>;
    final weather =
        (json['weather'] as List<dynamic>).first as Map<String, dynamic>;
    final sys = json['sys'] as Map<String, dynamic>;
    final coord = json['coord'] as Map<String, dynamic>;
    final offset = json['timezone'] as int? ?? 0;
    return CurrentWeatherModel(
      city: json['name'] as String? ?? '',
      country: sys['country'] as String? ?? '',
      temperature: (main['temp'] as num).toDouble(),
      feelsLike: (main['feels_like'] as num).toDouble(),
      minTemperature: (main['temp_min'] as num).toDouble(),
      maxTemperature: (main['temp_max'] as num).toDouble(),
      humidity: main['humidity'] as int,
      pressure: main['pressure'] as int,
      windSpeed: ((json['wind'] as Map<String, dynamic>)['speed'] as num)
          .toDouble(),
      visibility: ((json['visibility'] as num?)?.toDouble() ?? 0) / 1000,
      description: weather['description'] as String? ?? '',
      iconCode: weather['icon'] as String? ?? '01d',
      conditionId: weather['id'] as int? ?? 800,
      sunrise: _cityDate(sys['sunrise'] as int, offset),
      sunset: _cityDate(sys['sunset'] as int, offset),
      timezoneOffset: offset,
      updatedAt: _cityDate(json['dt'] as int, offset),
      latitude: (coord['lat'] as num).toDouble(),
      longitude: (coord['lon'] as num).toDouble(),
    );
  }

  static DateTime _cityDate(int timestamp, int offset) =>
      DateTime.fromMillisecondsSinceEpoch(
        timestamp * 1000,
        isUtc: true,
      ).add(Duration(seconds: offset));
}
