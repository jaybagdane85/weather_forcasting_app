import 'dart:async';
import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/city_model.dart';
import '../models/current_weather_model.dart';

class WeatherApiException implements Exception {
  const WeatherApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class WeatherApiProvider {
  WeatherApiProvider(this._supabase);

  final SupabaseClient? _supabase;

  Future<CurrentWeatherModel> currentByCity(String city) async {
    final data = await _invoke({'action': 'current', 'city': city});
    return CurrentWeatherModel.fromJson(data);
  }

  Future<CurrentWeatherModel> currentByCoordinates(
    double lat,
    double lon,
  ) async {
    final data = await _invoke({'action': 'current', 'lat': lat, 'lon': lon});
    return CurrentWeatherModel.fromJson(data);
  }

  Future<Map<String, dynamic>> forecastByCoordinates(double lat, double lon) =>
      _invoke({'action': 'forecast', 'lat': lat, 'lon': lon});

  Future<List<CityModel>> searchCities(String query) async {
    final data = await _invoke({
      'action': 'geocode',
      'query': query,
      'limit': 6,
    });
    final results = data['results'];
    if (results is! List<dynamic>) {
      throw const WeatherApiException(
        'The location service returned an unexpected response.',
      );
    }
    return results
        .whereType<Map<String, dynamic>>()
        .map(CityModel.fromJson)
        .toList();
  }

  Future<CityModel?> reverseGeocode(double lat, double lon) async {
    final data = await _invoke({
      'action': 'reverse-geocode',
      'lat': lat,
      'lon': lon,
    });
    final result = data['result'];
    if (result == null) return null;
    if (result is! Map<String, dynamic>) {
      throw const WeatherApiException(
        'The location service returned an unexpected response.',
      );
    }
    return CityModel.fromJson(result);
  }

  Future<Map<String, dynamic>> _invoke(Map<String, dynamic> body) async {
    final client = _supabase;
    if (client == null) {
      throw const WeatherApiException(
        'Supabase is not initialized. Add your project URL and anon key '
        'in main.dart.',
      );
    }
    try {
      final response = await client.functions
          .invoke('get-weather', body: body)
          .timeout(const Duration(seconds: 20));
      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw const WeatherApiException(
          'The weather gateway returned an unexpected response.',
        );
      }
      if (data['error'] case final String message) {
        throw WeatherApiException(message);
      }
      return data;
    } on WeatherApiException {
      rethrow;
    } on FunctionException catch (error) {
      final details = error.details;
      final message = _functionErrorMessage(details);
      if (error.status == 404) {
        throw const WeatherApiException(
          'We couldn’t find that city. Check the spelling and try again.',
        );
      }
      if (error.status == 429) {
        throw const WeatherApiException(
          'Weather service request limit reached. Please try again shortly.',
        );
      }
      if (error.status >= 500) {
        throw const WeatherApiException(
          'Weather service is temporarily unavailable. Please try again.',
        );
      }
      if (error.status == 401 || error.status == 403) {
        throw const WeatherApiException(
          'Supabase rejected the request. Check your project configuration.',
        );
      }
      throw WeatherApiException(
        message ?? 'Weather request failed (${error.status}).',
      );
    } on TimeoutException {
      throw const WeatherApiException(
        'The request timed out. Check your connection and retry.',
      );
    } on AuthException {
      throw const WeatherApiException(
        'Supabase rejected the request. Check the project URL and anon key.',
      );
    } on Exception {
      throw const WeatherApiException(
        'Unable to reach Supabase. Check your internet connection and project configuration.',
      );
    }
  }

  String? _functionErrorMessage(Object? details) {
    Object? payload = details;
    if (payload is String) {
      try {
        payload = jsonDecode(payload);
      } on FormatException {
        return null;
      }
    }
    if (payload is Map) {
      final error = payload['error'] ?? payload['message'];
      return error is String && error.isNotEmpty ? error : null;
    }
    return null;
  }
}
