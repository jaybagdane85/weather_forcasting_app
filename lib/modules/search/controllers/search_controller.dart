import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/city_model.dart';
import '../../../services/storage_service.dart';
import '../../../services/weather_service.dart';
import '../../home/controllers/home_controller.dart';

class CitySearchController extends GetxController {
  CitySearchController(this._weatherService, this._storage);
  final WeatherService _weatherService;
  final StorageService _storage;

  final inputController = TextEditingController();
  final query = ''.obs;
  final isSearching = false.obs;
  final errorMessage = ''.obs;
  final suggestions = <CityModel>[].obs;
  final recentCities = <CityModel>[].obs;
  final favoriteRevision = 0.obs;
  Timer? _debounce;
  int _searchGeneration = 0;

  @override
  void onInit() {
    super.onInit();
    recentCities.assignAll(_storage.recentCities);
  }

  void onQueryChanged(String value) {
    query.value = value.trim();
    errorMessage.value = '';
    _debounce?.cancel();
    final generation = ++_searchGeneration;
    if (query.value.length < 2) {
      suggestions.clear();
      isSearching.value = false;
      return;
    }
    isSearching.value = true;
    _debounce = Timer(
      const Duration(milliseconds: 450),
      () => _search(query.value, generation),
    );
  }

  Future<void> _search(String searchQuery, int generation) async {
    try {
      final results = await _weatherService.searchCities(searchQuery);
      if (generation != _searchGeneration) return;
      suggestions.assignAll(results);
      if (suggestions.isEmpty) {
        errorMessage.value = 'No matching cities found.';
      }
    } catch (error) {
      if (generation != _searchGeneration) return;
      errorMessage.value = error.toString().replaceFirst('Exception: ', '');
    } finally {
      if (generation == _searchGeneration) isSearching.value = false;
    }
  }

  Future<void> selectCity(CityModel city) async {
    final home = Get.find<HomeController>();
    Get.back();
    await home.loadCityModel(city);
  }

  Future<void> toggleFavorite(CityModel city) async {
    await _storage.toggleFavorite(city);
    favoriteRevision.value++;
  }

  bool isFavorite(CityModel city) => _storage.isFavorite(city);

  @override
  void onClose() {
    _debounce?.cancel();
    inputController.dispose();
    super.onClose();
  }
}
