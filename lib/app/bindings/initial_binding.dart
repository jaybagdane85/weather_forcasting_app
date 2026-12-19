import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/providers/weather_api_provider.dart';
import '../../services/location_service.dart';
import '../../services/storage_service.dart';
import '../../services/weather_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(StorageService(), permanent: true);
    final supabaseClient = Get.isRegistered<SupabaseClient>()
        ? Get.find<SupabaseClient>()
        : null;
    Get.put(WeatherApiProvider(supabaseClient), permanent: true);
    Get.put(WeatherService(Get.find<WeatherApiProvider>()), permanent: true);
    Get.put(LocationService(Get.find<WeatherService>()), permanent: true);
  }
}
