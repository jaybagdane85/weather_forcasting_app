import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../app/theme/app_colors.dart';
import '../data/models/hourly_forecast_model.dart';

class TemperatureChart extends StatelessWidget {
  const TemperatureChart({super.key, required this.hours});
  final List<HourlyForecastModel> hours;

  @override
  Widget build(BuildContext context) {
    if (hours.isEmpty) return const SizedBox.shrink();
    final values = hours.map((e) => e.temperature).toList();
    final min = values.reduce((a, b) => a < b ? a : b) - 2;
    final max = values.reduce((a, b) => a > b ? a : b) + 2;
    return SizedBox(
      height: 170,
      child: LineChart(
        LineChartData(
          minY: min,
          maxY: max == min ? min + 1 : max,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: const FlTitlesData(
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          lineTouchData: const LineTouchData(enabled: true),
          lineBarsData: [
            LineChartBarData(
              spots: List.generate(
                values.length,
                (index) => FlSpot(index.toDouble(), values[index]),
              ),
              isCurved: true,
              color: AppColors.blue,
              barWidth: 3,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: AppColors.blue.withValues(alpha: .10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
