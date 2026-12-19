import 'package:flutter/material.dart';

abstract final class WeatherIconHelper {
  static IconData iconFor(String code) {
    switch (code.substring(0, 2)) {
      case '01':
        return code.endsWith('n')
            ? Icons.nightlight_round
            : Icons.wb_sunny_rounded;
      case '02':
        return code.endsWith('n')
            ? Icons.cloud_circle_rounded
            : Icons.wb_cloudy_rounded;
      case '03':
      case '04':
        return Icons.cloud_rounded;
      case '09':
      case '10':
        return Icons.water_drop_rounded;
      case '11':
        return Icons.thunderstorm_rounded;
      case '13':
        return Icons.ac_unit_rounded;
      case '50':
        return Icons.blur_on_rounded;
      default:
        return Icons.wb_cloudy_rounded;
    }
  }

  static Color colorFor(String code) => code.startsWith('01')
      ? const Color(0xFFFFC857)
      : code.startsWith('09') || code.startsWith('10') || code.startsWith('11')
      ? const Color(0xFF73B8FF)
      : const Color(0xFFE8F2FF);
}
