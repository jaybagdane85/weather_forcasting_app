import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../data/models/current_weather_model.dart';
import '../../../utils/date_formatter.dart';
import '../../../widgets/current_weather_card.dart';
import '../../../widgets/daily_forecast_card.dart';
import '../../../widgets/error_widget.dart';
import '../../../widgets/hourly_forecast_card.dart';
import '../../../widgets/loading_widget.dart';
import '../../../widgets/temperature_chart.dart';
import '../../../widgets/weather_background.dart';
import '../../../widgets/weather_details_card.dart';
import '../../../widgets/skycast_bottom_navigation.dart';
import '../../favorites/views/favorites_screen.dart';
import '../../forecast/views/forecast_screen.dart';
import '../../settings/views/settings_screen.dart';
import '../controllers/home_controller.dart';

class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Obx(() {
    final pages = <Widget>[
      _dashboard(context),
      const ForecastScreen(),
      const FavoritesScreen(),
      const SettingsScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: controller.selectedTab.value, children: pages),
      bottomNavigationBar: SkyCastBottomNavigation(
        selectedIndex: controller.selectedTab.value,
        savedCount: controller.favorites.length,
        onSelected: controller.setTab,
      ),
    );
  });

  Widget _dashboard(BuildContext context) => Obx(() {
    if (controller.isLoading.value && controller.currentWeather.value == null) {
      return const LoadingWidget();
    }
    final weather = controller.currentWeather.value;
    if (weather == null) {
      return WeatherErrorWidget(
        message: controller.errorMessage.value,
        onRetry: controller.refreshWeather,
        onSearch: () => Get.toNamed(AppRoutes.search),
      );
    }
    return RefreshIndicator(
      onRefresh: controller.refreshWeather,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _hero(context, weather)),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Weather details', style: AppTextStyles.section),
                        SizedBox(height: 3),
                        Text(
                          'A closer look at today',
                          style: AppTextStyles.label,
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.update_rounded,
                            size: 13,
                            color: AppColors.blue,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            DateFormatter.updated(weather.updatedAt),
                            style: AppTextStyles.label.copyWith(fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 13),
                _details(weather),
                const SizedBox(height: 25),
                _sectionHeading(
                  context,
                  'Hourly forecast',
                  'Next 24 hours',
                  icon: Icons.schedule_rounded,
                ),
                const SizedBox(height: 13),
                SizedBox(
                  height: 120,
                  child: controller.forecast.value?.hourly.isNotEmpty == true
                      ? ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: controller.forecast.value!.hourly.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 9),
                          itemBuilder: (context, index) => HourlyForecastCard(
                            forecast: controller.forecast.value!.hourly[index],
                            isCurrent: index == 0,
                          ),
                        )
                      : const Center(
                          child: Text('Hourly forecast unavailable'),
                        ),
                ),
                const SizedBox(height: 24),
                _sectionHeading(
                  context,
                  '5-day forecast',
                  'Plan ahead',
                  icon: Icons.calendar_today_rounded,
                ),
                const SizedBox(height: 13),
                _dailyForecast(context),
                const SizedBox(height: 17),
                _sectionHeading(
                  context,
                  'Sun & temperature',
                  'Today',
                  icon: Icons.wb_twilight_rounded,
                ),
                const SizedBox(height: 13),
                _chartCard(context),
                if (controller.errorMessage.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    controller.errorMessage.value,
                    style: const TextStyle(color: Colors.deepOrange),
                  ),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  });

  Widget _hero(BuildContext context, CurrentWeatherModel weather) =>
      WeatherBackground(
        night: weather.iconCode.endsWith('n'),
        conditionId: weather.conditionId,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 23),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .22),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: .38),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.navy.withValues(alpha: .14),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          'assets/images/weather_logo.png',
                          fit: BoxFit.cover,
                          filterQuality: FilterQuality.high,
                          semanticLabel: 'SkyCast weather logo',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SkyCast',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -.4,
                          ),
                        ),
                        Text(
                          'WEATHER, BEAUTIFULLY CLEAR',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 8,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    _HeroAction(
                      icon: Icons.my_location_rounded,
                      tooltip: 'Use current location',
                      onPressed: controller.loadCurrentLocation,
                    ),
                    const SizedBox(width: 8),
                    _HeroAction(
                      icon: Icons.search_rounded,
                      tooltip: 'Search city',
                      onPressed: () => Get.toNamed(AppRoutes.search),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                CurrentWeatherCard(
                  weather: weather,
                  favorite: controller.isFavorite.value,
                  onFavorite: controller.toggleCurrentFavorite,
                ),
                const SizedBox(height: 12),
                _liveUpdateBar(context, weather),
              ],
            ),
          ),
        ),
      );

  Widget _liveUpdateBar(BuildContext context, CurrentWeatherModel weather) {
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 8, 7, 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .13),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.white.withValues(alpha: .17)),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.teal,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'LIVE WEATHER',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: .8,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Updated ${DateFormatter.updated(weather.updatedAt)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: .76),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Refresh weather',
            visualDensity: VisualDensity.compact,
            onPressed: controller.isRefreshing.value
                ? null
                : controller.refreshWeather,
            icon: controller.isRefreshing.value
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(
                    Icons.refresh_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeading(
    BuildContext context,
    String title,
    String subtitle, {
    required IconData icon,
  }) => Row(
    children: [
      Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: AppColors.blue.withValues(alpha: .10),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, size: 18, color: AppColors.blue),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTextStyles.section),
            const SizedBox(height: 2),
            Text(subtitle, style: AppTextStyles.label),
          ],
        ),
      ),
    ],
  );

  Widget _details(CurrentWeatherModel weather) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = constraints.maxWidth >= 680 ? 4 : 2;
      return GridView.count(
        crossAxisCount: columns,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: columns == 4 ? 1.35 : 1.55,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        children: [
          WeatherDetailsCard(
            icon: Icons.water_drop_outlined,
            label: 'Humidity',
            value: '${weather.humidity}',
            unit: '%',
          ),
          WeatherDetailsCard(
            icon: Icons.air_rounded,
            label: 'Wind speed',
            value: weather.windSpeed.toStringAsFixed(1),
            unit: ' m/s',
          ),
          WeatherDetailsCard(
            icon: Icons.speed_rounded,
            label: 'Pressure',
            value: '${weather.pressure}',
            unit: ' hPa',
          ),
          WeatherDetailsCard(
            icon: Icons.visibility_outlined,
            label: 'Visibility',
            value: weather.visibility.toStringAsFixed(1),
            unit: ' km',
          ),
          WeatherDetailsCard(
            icon: Icons.thermostat_rounded,
            label: 'Feels like',
            value: weather.feelsLike.round().toString(),
            unit: '°',
          ),
          const WeatherDetailsCard(
            icon: Icons.wb_sunny_outlined,
            label: 'UV index',
            value: 'N/A',
            unit: '',
          ),
        ],
      );
    },
  );

  Widget _dailyForecast(BuildContext context) {
    final days = controller.forecast.value?.daily ?? [];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white.withValues(alpha: .07)
              : AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(
              alpha: Theme.of(context).brightness == Brightness.dark
                  ? .10
                  : .04,
            ),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: days.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(20),
              child: Text('Daily forecast unavailable.'),
            )
          : Column(
              children: days
                  .map((day) => DailyForecastCard(forecast: day))
                  .toList(),
            ),
    );
  }

  Widget _chartCard(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 15, 16, 8),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.white.withValues(alpha: .07)
            : AppColors.border,
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.wb_sunny_outlined,
              color: AppColors.blue,
              size: 19,
            ),
            const SizedBox(width: 8),
            Text(
              'Sunrise  ${DateFormatter.time(controller.currentWeather.value!.sunrise)}',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            const Icon(
              Icons.nights_stay_outlined,
              color: AppColors.blue,
              size: 18,
            ),
            const SizedBox(width: 6),
            Text(
              DateFormatter.time(controller.currentWeather.value!.sunset),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 11),
        TemperatureChart(hours: controller.forecast.value?.hourly ?? []),
      ],
    ),
  );
}

class _HeroAction extends StatelessWidget {
  const _HeroAction({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: Colors.white.withValues(alpha: .16),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    ),
  );
}
