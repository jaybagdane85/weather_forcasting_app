import 'package:get/get.dart';
import '../../../services/location_service.dart';
import '../../../services/storage_service.dart';
import '../../../services/weather_service.dart';
import '../controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(
      () => HomeController(
        Get.find<WeatherService>(),
        Get.find<LocationService>(),
        Get.find<StorageService>(),
      ),
      fenix: true,
    );
  }
}
