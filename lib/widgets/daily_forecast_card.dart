import 'package:flutter/material.dart';
import '../data/models/forecast_model.dart';
import '../utils/date_formatter.dart';
import '../utils/weather_icon_helper.dart';

class DailyForecastCard extends StatelessWidget {
  const DailyForecastCard({super.key, required this.forecast});
  final DailyForecastModel forecast;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 11),
    child: Row(
      children: [
        SizedBox(
          width: 54,
          child: Text(
            DateFormatter.shortDay(forecast.date),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: 8),
        Icon(
          WeatherIconHelper.iconFor(forecast.iconCode),
          color: WeatherIconHelper.colorFor(forecast.iconCode),
          size: 22,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            forecast.description.toLowerCase().replaceFirstMapped(
              RegExp(r'^\w'),
              (m) => m.group(0)!.toUpperCase(),
            ),
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        Text(
          '${forecast.minTemperature.round()}°',
          style: TextStyle(color: Theme.of(context).hintColor),
        ),
        const SizedBox(width: 16),
        Text(
          '${forecast.maxTemperature.round()}°',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ],
    ),
  );
}
