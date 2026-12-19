import 'package:flutter/material.dart';
import '../app/theme/app_colors.dart';
import '../data/models/hourly_forecast_model.dart';
import '../utils/date_formatter.dart';
import '../utils/weather_icon_helper.dart';

class HourlyForecastCard extends StatelessWidget {
  const HourlyForecastCard({
    super.key,
    required this.forecast,
    this.isCurrent = false,
  });
  final HourlyForecastModel forecast;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 72,
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(
        color: isCurrent
            ? AppColors.blue.withValues(alpha: dark ? .24 : .10)
            : Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isCurrent
              ? AppColors.blue.withValues(alpha: .36)
              : (dark
                    ? Colors.white.withValues(alpha: .06)
                    : const Color(0xFFEAF0F7)),
        ),
      ),
      child: Column(
        children: [
          Text(
            isCurrent ? 'Now' : DateFormatter.hour(forecast.time),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Icon(
            WeatherIconHelper.iconFor(forecast.iconCode),
            color: WeatherIconHelper.colorFor(forecast.iconCode),
            size: 25,
          ),
          const SizedBox(height: 10),
          Text(
            '${forecast.temperature.round()}°',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
