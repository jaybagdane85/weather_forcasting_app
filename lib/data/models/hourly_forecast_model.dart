class HourlyForecastModel {
  const HourlyForecastModel({
    required this.time,
    required this.temperature,
    required this.iconCode,
    required this.description,
  });

  final DateTime time;
  final double temperature;
  final String iconCode;
  final String description;
}
