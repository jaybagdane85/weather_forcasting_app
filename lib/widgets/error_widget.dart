import 'package:flutter/material.dart';
import '../app/theme/app_colors.dart';

class WeatherErrorWidget extends StatelessWidget {
  const WeatherErrorWidget({
    super.key,
    required this.message,
    required this.onRetry,
    this.onSearch,
  });
  final String message;
  final VoidCallback onRetry;
  final VoidCallback? onSearch;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_rounded, size: 56, color: AppColors.blue),
          const SizedBox(height: 16),
          Text(
            'Forecast unavailable',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            children: [
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
              if (onSearch != null)
                OutlinedButton.icon(
                  onPressed: onSearch,
                  icon: const Icon(Icons.search),
                  label: const Text('Search city'),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}
