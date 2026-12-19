import 'package:get/get.dart';
import '../../../services/storage_service.dart';
import '../../../services/weather_service.dart';
import '../controllers/search_controller.dart';

class SearchBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CitySearchController>(
      () => CitySearchController(
        Get.find<WeatherService>(),
        Get.find<StorageService>(),
      ),
    );
  }
}
