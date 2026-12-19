import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../app/theme/app_colors.dart';
import '../data/models/city_model.dart';
import '../data/models/current_weather_model.dart';
import '../services/weather_service.dart';
import '../utils/weather_icon_helper.dart';

class SavedWeatherCard extends StatefulWidget {
  const SavedWeatherCard({
    super.key,
    required this.city,
    required this.onTap,
    required this.onRemove,
  });

  final CityModel city;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  State<SavedWeatherCard> createState() => _SavedWeatherCardState();
}

class _SavedWeatherCardState extends State<SavedWeatherCard> {
  late Future<CurrentWeatherModel> _weather;

  @override
  void initState() {
    super.initState();
    _loadWeather();
  }

  @override
  void didUpdateWidget(covariant SavedWeatherCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.city.latitude != widget.city.latitude ||
        oldWidget.city.longitude != widget.city.longitude) {
      _loadWeather();
    }
  }

  void _loadWeather() {
    _weather = Get.find<WeatherService>().currentByCoordinates(
      widget.city.latitude,
      widget.city.longitude,
    );
  }

  void _retryWeather() {
    setState(_loadWeather);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<CurrentWeatherModel>(
    future: _weather,
    builder: (context, snapshot) {
      final weather = snapshot.data;
      final dark = Theme.of(context).brightness == Brightness.dark;
      final gradient = dark
          ? const [Color(0xFF20365D), Color(0xFF172844)]
          : const [Color(0xFFFFFFFF), Color(0xFFF1F7FF)];

      return Semantics(
        button: true,
        label: 'Weather for ${widget.city.label}',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(26),
            onTap: widget.onTap,
            child: Ink(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: gradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: dark
                      ? Colors.white.withValues(alpha: .13)
                      : AppColors.blue.withValues(alpha: .11),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.navy.withValues(alpha: dark ? .20 : .065),
                    blurRadius: 24,
                    offset: const Offset(0, 9),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: Stack(
                  children: [
                    Positioned(
                      right: -42,
                      top: -52,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.sky.withValues(
                            alpha: dark ? .08 : .13,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(17),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _header(context),
                          const SizedBox(height: 15),
                          if (snapshot.connectionState ==
                              ConnectionState.waiting)
                            _loading(context)
                          else if (snapshot.hasError || weather == null)
                            _error(context)
                          else
                            _weatherContent(context, weather),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _header(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return Row(
      children: [
        Container(
          width: 39,
          height: 39,
          decoration: BoxDecoration(
            color: AppColors.blue.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.location_city_rounded,
            color: AppColors.blue,
            size: 21,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.city.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.25,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                widget.city.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Remove saved city',
          onPressed: widget.onRemove,
          style: IconButton.styleFrom(
            backgroundColor: const Color(0xFFFFEDF1),
            foregroundColor: const Color(0xFFE45C78),
            minimumSize: const Size(40, 40),
          ),
          icon: const Icon(Icons.bookmark_remove_rounded, size: 20),
        ),
      ],
    );
  }

  Widget _loading(BuildContext context) => SizedBox(
    height: 122,
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: AppColors.blue,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Loading current conditions…',
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: AppColors.muted),
          ),
        ],
      ),
    ),
  );

  Widget _error(BuildContext context) => SizedBox(
    height: 122,
    child: Row(
      children: [
        const Icon(Icons.cloud_off_rounded, color: AppColors.muted, size: 28),
        const SizedBox(width: 12),
        const Expanded(
          child: Text(
            'Current conditions are unavailable.',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Retry weather request',
          onPressed: _retryWeather,
          icon: const Icon(Icons.refresh_rounded, color: AppColors.blue),
        ),
      ],
    ),
  );

  Widget _weatherContent(BuildContext context, CurrentWeatherModel weather) {
    final foreground = Theme.of(context).colorScheme.onSurface;
    final secondary =
        Theme.of(context).textTheme.bodySmall?.color ?? AppColors.muted;
    final description = weather.description.isEmpty
        ? 'Current conditions'
        : weather.description[0].toUpperCase() +
              weather.description.substring(1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
                      color: foreground,
                      fontSize: 56,
                      height: .98,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: secondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Feels like ${weather.feelsLike.round()}°  ·  '
                    '${weather.minTemperature.round()}° / '
                    '${weather.maxTemperature.round()}°',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: secondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              WeatherIconHelper.iconFor(weather.iconCode),
              size: 66,
              color: WeatherIconHelper.colorFor(weather.iconCode),
              shadows: const [Shadow(color: Color(0x222878E5), blurRadius: 18)],
            ),
          ],
        ),
        const SizedBox(height: 15),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: AppColors.blue.withValues(
              alpha: Theme.of(context).brightness == Brightness.dark
                  ? .18
                  : .07,
            ),
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: AppColors.blue.withValues(alpha: .09)),
          ),
          child: Row(
            children: [
              Expanded(
                child: _Metric(
                  icon: Icons.water_drop_outlined,
                  label: 'HUMIDITY',
                  value: '${weather.humidity}%',
                ),
              ),
              _metricDivider(context),
              Expanded(
                child: _Metric(
                  icon: Icons.air_rounded,
                  label: 'WIND',
                  value: '${weather.windSpeed.toStringAsFixed(1)} m/s',
                ),
              ),
              _metricDivider(context),
              Expanded(
                child: _Metric(
                  icon: Icons.speed_rounded,
                  label: 'PRESSURE',
                  value: '${weather.pressure} hPa',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _metricDivider(BuildContext context) => Container(
    height: 33,
    width: 1,
    margin: const EdgeInsets.symmetric(horizontal: 8),
    color: Theme.of(context).brightness == Brightness.dark
        ? Colors.white.withValues(alpha: .13)
        : AppColors.blue.withValues(alpha: .12),
  );
}

class _Metric extends StatelessWidget {
  const _Metric({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Icon(icon, size: 13, color: AppColors.blue),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 8,
                letterSpacing: .35,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(
          value,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    ],
  );
}
