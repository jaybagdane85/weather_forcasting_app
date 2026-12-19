import '../data/models/city_model.dart';
import '../data/models/current_weather_model.dart';
import '../data/models/forecast_model.dart';
import '../data/models/hourly_forecast_model.dart';
import '../data/providers/weather_api_provider.dart';

class WeatherService {
  WeatherService(this._provider);
  final WeatherApiProvider _provider;

  Future<CurrentWeatherModel> currentByCity(String city) =>
      _provider.currentByCity(city);

  Future<CurrentWeatherModel> currentByCoordinates(double lat, double lon) =>
      _provider.currentByCoordinates(lat, lon);

  Future<List<CityModel>> searchCities(String query) =>
      _provider.searchCities(query);

  Future<CityModel?> reverseGeocode(double lat, double lon) =>
      _provider.reverseGeocode(lat, lon);

  Future<ForecastModel> forecast(double lat, double lon) async {
    final json = await _provider.forecastByCoordinates(lat, lon);
    final entries = json['list'] as List<dynamic>? ?? [];
    final timezoneOffset =
        (json['city'] as Map<String, dynamic>?)?['timezone'] as int? ?? 0;
    final hourly = entries.take(8).map((entry) {
      final item = entry as Map<String, dynamic>;
      final weather =
          (item['weather'] as List<dynamic>).first as Map<String, dynamic>;
      return HourlyForecastModel(
        time: _cityDate(item['dt'] as int, timezoneOffset),
        temperature: ((item['main'] as Map<String, dynamic>)['temp'] as num)
            .toDouble(),
        iconCode: weather['icon'] as String? ?? '01d',
        description: weather['description'] as String? ?? '',
      );
    }).toList();

    final byDay = <String, List<Map<String, dynamic>>>{};
    for (final entry in entries) {
      final item = entry as Map<String, dynamic>;
      final date = _cityDate(item['dt'] as int, timezoneOffset);
      final key = '${date.year}-${date.month}-${date.day}';
      byDay.putIfAbsent(key, () => []).add(item);
    }
    final daily = byDay.values
        .map((items) {
          final temps = items
              .map((item) => item['main'] as Map<String, dynamic>)
              .toList();
          final midday = items.firstWhere((item) {
            final hour = _cityDate(item['dt'] as int, timezoneOffset).hour;
            return hour >= 11 && hour <= 14;
          }, orElse: () => items[items.length ~/ 2]);
          final weather =
              (midday['weather'] as List<dynamic>).first
                  as Map<String, dynamic>;
          return DailyForecastModel(
            date: _cityDate(midday['dt'] as int, timezoneOffset),
            minTemperature: temps
                .map((e) => (e['temp_min'] as num).toDouble())
                .reduce((a, b) => a < b ? a : b),
            maxTemperature: temps
                .map((e) => (e['temp_max'] as num).toDouble())
                .reduce((a, b) => a > b ? a : b),
            iconCode: weather['icon'] as String? ?? '01d',
            description: weather['description'] as String? ?? '',
            conditionId: weather['id'] as int? ?? 800,
          );
        })
        .take(5)
        .toList();
    if (entries.isEmpty) {
      throw const WeatherApiException(
        'No forecast data is available for this location.',
      );
    }
    return ForecastModel(hourly: hourly, daily: daily);
  }

  DateTime _cityDate(int timestamp, int offset) =>
      DateTime.fromMillisecondsSinceEpoch(
        timestamp * 1000,
        isUtc: true,
      ).add(Duration(seconds: offset));
}
