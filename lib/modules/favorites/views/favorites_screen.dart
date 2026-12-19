import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/theme/app_colors.dart';
import '../../home/controllers/home_controller.dart';
import '../../../widgets/page_header.dart';
import '../../../widgets/saved_weather_card.dart';

class FavoritesScreen extends GetView<HomeController> {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) => Obx(() {
    final cities = controller.favorites;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        const PageHeader(
          title: 'Saved places',
          subtitle: 'Your favorite cities, close at hand',
          icon: Icons.favorite_rounded,
        ),
        const SizedBox(height: 20),
        if (cities.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white.withValues(alpha: .08)
                    : AppColors.border,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.navy.withValues(alpha: .04),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.bookmark_add_outlined,
                  size: 42,
                  color: AppColors.blue,
                ),
                SizedBox(height: 12),
                Text(
                  'No favorite cities yet',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 6),
                Text(
                  'Tap the heart on a city’s weather card to save it.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else
          ...cities.map(
            (city) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: SavedWeatherCard(
                key: ValueKey('${city.latitude},${city.longitude}'),
                city: city,
                onRemove: () => controller.toggleFavorite(city),
                onTap: () async {
                  controller.setTab(0);
                  await controller.loadCityModel(city);
                },
              ),
            ),
          ),
      ],
    );
  });
}
