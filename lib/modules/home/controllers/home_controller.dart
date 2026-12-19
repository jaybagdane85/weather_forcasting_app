import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/city_model.dart';
import '../../../data/models/current_weather_model.dart';
import '../../../data/models/forecast_model.dart';
import '../../../services/location_service.dart';
import '../../../services/storage_service.dart';
import '../../../services/weather_service.dart';

class HomeController extends GetxController with WidgetsBindingObserver {
  HomeController(this._weatherService, this._locationService, this._storage);

  final WeatherService _weatherService;
  final LocationService _locationService;
  final StorageService _storage;

  final selectedTab = 0.obs;
  final isLoading = true.obs;
  final isRefreshing = false.obs;
  final isDarkMode = false.obs;
  final errorMessage = ''.obs;
  final currentWeather = Rxn<CurrentWeatherModel>();
  final forecast = Rxn<ForecastModel>();
  final recentCities = <CityModel>[].obs;
  final favorites = <CityModel>[].obs;
  final isFavorite = false.obs;
  Timer? _refreshTimer;
  DateTime? _lastRefreshAt;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _refreshTimer = Timer.periodic(
      const Duration(minutes: 10),
      (_) => _refreshIfDue(),
    );
    _initialize();
  }

  @override
  void onClose() {
    _refreshTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshIfDue();
  }

  void _refreshIfDue() {
    if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed ||
        isLoading.value ||
        isRefreshing.value) {
      return;
    }
    final lastRefresh = _lastRefreshAt;
    if (lastRefresh != null &&
        DateTime.now().difference(lastRefresh) < const Duration(minutes: 10)) {
      return;
    }
    unawaited(refreshWeather());
  }

  Future<void> _initialize() async {
    try {
      await _storage.init();
      isDarkMode.value = _storage.darkMode;
      Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
      recentCities.assignAll(_storage.recentCities);
      favorites.assignAll(_storage.favorites);
      await loadCity('Lahore');
    } catch (error) {
      errorMessage.value = error.toString();
      isLoading.value = false;
    }
  }

  Future<void> loadCity(String city, {bool showLoading = true}) async {
    if (showLoading) isLoading.value = true;
    errorMessage.value = '';
    try {
      await _updateWeather(await _weatherService.currentByCity(city));
    } catch (error) {
      errorMessage.value = _friendlyError(error);
    } finally {
      isLoading.value = false;
      isRefreshing.value = false;
    }
  }

  Future<void> loadCityModel(CityModel city) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      await _updateWeather(
        await _weatherService.currentByCoordinates(
          city.latitude,
          city.longitude,
        ),
      );
    } catch (error) {
      errorMessage.value = _friendlyError(error);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshWeather() async {
    isRefreshing.value = true;
    final weather = currentWeather.value;
    if (weather == null) {
      await loadCity('Lahore');
      return;
    }
    errorMessage.value = '';
    try {
      await _updateWeather(
        await _weatherService.currentByCoordinates(
          weather.latitude,
          weather.longitude,
        ),
      );
    } catch (error) {
      errorMessage.value = _friendlyError(error);
    } finally {
      isRefreshing.value = false;
    }
  }

  Future<void> loadCurrentLocation() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      await _updateWeather(await _locationService.currentLocationWeather());
    } catch (error) {
      errorMessage.value = _friendlyError(error);
      Get.snackbar(
        'Location unavailable',
        errorMessage.value,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(14),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _updateWeather(CurrentWeatherModel result) async {
    currentWeather.value = result;
    _lastRefreshAt = DateTime.now();
    await _loadForecast(result.latitude, result.longitude);
    final city = CityModel(
      name: result.city,
      country: result.country,
      latitude: result.latitude,
      longitude: result.longitude,
    );
    await _storage.addRecent(city);
    recentCities.assignAll(_storage.recentCities);
    _syncFavorite(city);
  }

  Future<void> _loadForecast(double lat, double lon) async {
    try {
      forecast.value = await _weatherService.forecast(lat, lon);
    } catch (error) {
      forecast.value = null;
      errorMessage.value = _friendlyError(error);
    }
  }

  Future<void> toggleCurrentFavorite() async {
    final weather = currentWeather.value;
    if (weather == null) return;
    final city = CityModel(
      name: weather.city,
      country: weather.country,
      latitude: weather.latitude,
      longitude: weather.longitude,
    );
    await _storage.toggleFavorite(city);
    favorites.assignAll(_storage.favorites);
    _syncFavorite(city);
  }

  Future<void> toggleFavorite(CityModel city) async {
    await _storage.toggleFavorite(city);
    favorites.assignAll(_storage.favorites);
    _syncFavorite(city);
  }

  bool hasFavorite(CityModel city) => _storage.isFavorite(city);

  void _syncFavorite(CityModel city) =>
      isFavorite.value = _storage.isFavorite(city);

  void toggleTheme() {
    isDarkMode.toggle();
    Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
    _storage.setDarkMode(isDarkMode.value);
  }

  void setTab(int index) => selectedTab.value = index;

  String _friendlyError(Object error) {
    final text = error.toString();
    return text.startsWith('Exception: ') ? text.substring(11) : text;
  }
}
