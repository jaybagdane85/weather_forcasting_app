import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/theme/app_colors.dart';
import '../controllers/search_controller.dart';

class SearchScreen extends GetView<CitySearchController> {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Search city')),
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
            child: TextField(
              controller: controller.inputController,
              autofocus: true,
              onChanged: controller.onQueryChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search a city…',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: Obx(
                  () => controller.query.isEmpty
                      ? const SizedBox.shrink()
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            controller.inputController.clear();
                            controller.onQueryChanged('');
                          },
                        ),
                ),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              final favoriteRevision = controller.favoriteRevision.value;
              if (controller.isSearching.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.query.isNotEmpty) {
                if (controller.errorMessage.isNotEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        controller.errorMessage.value,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                return ListView(
                  key: ValueKey(favoriteRevision),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: controller.suggestions
                      .map(
                        (city) => _CityTile(
                          name: city.name,
                          subtitle: [city.state, city.country]
                              .whereType<String>()
                              .where((v) => v.isNotEmpty)
                              .join(', '),
                          isFavorite: controller.isFavorite(city),
                          onTap: () => controller.selectCity(city),
                          onFavorite: () => controller.toggleFavorite(city),
                        ),
                      )
                      .toList(),
                );
              }
              final recent = controller.recentCities;
              return ListView(
                key: ValueKey(favoriteRevision),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  if (recent.isNotEmpty)
                    const Padding(
                      padding: EdgeInsets.fromLTRB(8, 6, 8, 8),
                      child: Text(
                        'RECENTLY VIEWED',
                        style: TextStyle(
                          color: AppColors.muted,
                          letterSpacing: 1.1,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ...recent.map(
                    (city) => _CityTile(
                      name: city.name,
                      subtitle: city.country,
                      isFavorite: controller.isFavorite(city),
                      onTap: () => controller.selectCity(city),
                      onFavorite: () => controller.toggleFavorite(city),
                    ),
                  ),
                  if (recent.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(28),
                      child: Text(
                        'Search by city name to see live weather.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              );
            }),
          ),
        ],
      ),
    ),
  );
}

class _CityTile extends StatelessWidget {
  const _CityTile({
    required this.name,
    required this.subtitle,
    required this.isFavorite,
    required this.onTap,
    required this.onFavorite,
  });
  final String name;
  final String subtitle;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    margin: const EdgeInsets.symmetric(vertical: 4),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: ListTile(
      leading: const CircleAvatar(
        backgroundColor: Color(0xFFEAF4FF),
        child: Icon(Icons.location_on_outlined, color: AppColors.blue),
      ),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w800)),
      subtitle: Text(subtitle),
      trailing: IconButton(
        tooltip: isFavorite ? 'Remove favorite' : 'Add favorite',
        icon: Icon(
          isFavorite ? Icons.favorite : Icons.favorite_border,
          color: isFavorite ? Colors.pink : null,
        ),
        onPressed: onFavorite,
      ),
      onTap: onTap,
    ),
  );
}
