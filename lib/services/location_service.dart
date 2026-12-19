import 'package:geolocator/geolocator.dart';
import '../data/models/current_weather_model.dart';
import 'weather_service.dart';

class LocationService {
  LocationService(this._weatherService);
  final WeatherService _weatherService;

  Future<CurrentWeatherModel> currentLocationWeather() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw Exception(
        'Location services are off. Enable GPS or search for a city.',
      );
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw Exception(
        'Location permission was denied. Search for a city instead.',
      );
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Location permission is blocked. Enable it in app settings or search for a city.',
      );
    }
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 15),
      ),
    );
    final city = await _weatherService.reverseGeocode(
      position.latitude,
      position.longitude,
    );
    final weather = await _weatherService.currentByCoordinates(
      position.latitude,
      position.longitude,
    );
    return city == null
        ? weather
        : weather.copyWith(city: city.name, country: city.country);
  }
}
