import 'package:flutter/material.dart';
import '../data/models/current_weather_model.dart';
import '../utils/date_formatter.dart';
import '../utils/weather_icon_helper.dart';

class CurrentWeatherCard extends StatelessWidget {
  const CurrentWeatherCard({
    super.key,
    required this.weather,
    required this.favorite,
    required this.onFavorite,
  });

  final CurrentWeatherModel weather;
  final bool favorite;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 370;
    final foreground = Colors.white;
    final localNow = DateTime.now().toUtc().add(
      Duration(seconds: weather.timezoneOffset),
    );
    final condition = weather.description.toLowerCase().replaceFirstMapped(
      RegExp(r'^\w'),
      (match) => match.group(0)!.toUpperCase(),
    );

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.fromLTRB(
        compact ? 16 : 20,
        compact ? 16 : 19,
        compact ? 16 : 20,
        compact ? 16 : 19,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        color: Colors.white.withValues(alpha: .13),
        border: Border.all(color: Colors.white.withValues(alpha: .22)),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -58,
            top: 12,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: .055),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.location_on_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${weather.city}, ${weather.country}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          DateFormatter.dayDate(localNow),
                          style: TextStyle(
                            color: foreground.withValues(alpha: .72),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Material(
                    color: Colors.white.withValues(alpha: .13),
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: favorite
                          ? 'Remove from favorites'
                          : 'Add to favorites',
                      onPressed: onFavorite,
                      icon: Icon(
                        favorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: favorite ? const Color(0xFFFFD2D8) : foreground,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${weather.temperature.round()}°',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: compact ? 72 : 84,
                            height: .98,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -6,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          condition,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Feels like ${weather.feelsLike.round()}°',
                          style: TextStyle(
                            color: foreground.withValues(alpha: .78),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Padding(
                    padding: const EdgeInsets.only(right: 4, bottom: 19),
                    child: Icon(
                      WeatherIconHelper.iconFor(weather.iconCode),
                      size: compact ? 76 : 94,
                      color: WeatherIconHelper.colorFor(weather.iconCode),
                      shadows: const [
                        Shadow(color: Color(0x33223B5D), blurRadius: 16),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Container(
                padding: EdgeInsets.symmetric(vertical: compact ? 10 : 12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .13),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: .09),
                  ),
                ),
                child: Row(
                  children: [
                    _TemperatureStat(
                      label: 'FEELS LIKE',
                      value: '${weather.feelsLike.round()}°',
                    ),
                    _divider(),
                    _TemperatureStat(
                      label: 'HIGH',
                      value: '${weather.maxTemperature.round()}°',
                    ),
                    _divider(),
                    _TemperatureStat(
                      label: 'LOW',
                      value: '${weather.minTemperature.round()}°',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _divider() => Container(
    height: 30,
    width: 1,
    color: Colors.white.withValues(alpha: .22),
  );
}

class _TemperatureStat extends StatelessWidget {
  const _TemperatureStat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: .68),
            fontSize: 9,
            letterSpacing: .9,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}
