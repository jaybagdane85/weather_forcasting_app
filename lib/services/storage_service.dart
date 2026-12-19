import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/city_model.dart';

class StorageService {
  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  List<CityModel> _readCities(String key) {
    final values = _prefs.getStringList(key) ?? [];
    return values
        .map(
          (value) =>
              CityModel.fromJson(jsonDecode(value) as Map<String, dynamic>),
        )
        .toList();
  }

  List<CityModel> get favorites => _readCities('favorites');
  List<CityModel> get recentCities => _readCities('recentCities');
  bool get darkMode => _prefs.getBool('darkMode') ?? false;

  Future<void> setDarkMode(bool enabled) => _prefs.setBool('darkMode', enabled);

  Future<void> addRecent(CityModel city) async {
    final values = recentCities
        .where(
          (item) =>
              item.name.toLowerCase() != city.name.toLowerCase() ||
              item.country != city.country,
        )
        .toList();
    values.insert(0, city);
    await _save('recentCities', values.take(8).toList());
  }

  Future<void> toggleFavorite(CityModel city) async {
    final values = favorites.toList();
    final index = values.indexWhere(
      (item) =>
          item.name.toLowerCase() == city.name.toLowerCase() &&
          item.country == city.country,
    );
    if (index >= 0) {
      values.removeAt(index);
    } else {
      values.add(city);
    }
    await _save('favorites', values);
  }

  bool isFavorite(CityModel city) => favorites.any(
    (item) =>
        item.name.toLowerCase() == city.name.toLowerCase() &&
        item.country == city.country,
  );

  Future<void> _save(String key, List<CityModel> cities) =>
      _prefs.setStringList(
        key,
        cities.map((city) => jsonEncode(city.toJson())).toList(),
      );
}
