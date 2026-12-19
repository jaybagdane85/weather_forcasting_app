import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../widgets/daily_forecast_card.dart';
import '../../../widgets/temperature_chart.dart';
import '../../../widgets/page_header.dart';
import '../../home/controllers/home_controller.dart';

class ForecastScreen extends GetView<HomeController> {
  const ForecastScreen({super.key});

  @override
  Widget build(BuildContext context) => Obx(() {
    final forecast = controller.forecast.value;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      children: [
        PageHeader(
          title: 'Forecast',
          subtitle: controller.currentWeather.value == null
              ? 'Your local outlook, at a glance'
              : 'Weather ahead in ${controller.currentWeather.value!.city}',
          icon: Icons.calendar_month_rounded,
        ),
        const SizedBox(height: 20),
        if (forecast == null)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text(
                'Forecast will appear when weather data is available.',
              ),
            ),
          )
        else ...[
          _SectionCard(
            title: 'Temperature trend',
            subtitle: 'Next 24 hours',
            child: TemperatureChart(hours: forecast.hourly),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: 'Next 5 days',
            subtitle: 'Daily conditions',
            child: Column(
              children: forecast.daily
                  .map((day) => DailyForecastCard(forecast: day))
                  .toList(),
            ),
          ),
        ],
      ],
    );
  });
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.section),
        const SizedBox(height: 4),
        Text(subtitle, style: AppTextStyles.label),
        const SizedBox(height: 14),
        child,
      ],
    ),
  );
}
