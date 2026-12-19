import 'hourly_forecast_model.dart';

class DailyForecastModel {
  const DailyForecastModel({
    required this.date,
    required this.minTemperature,
    required this.maxTemperature,
    required this.iconCode,
    required this.description,
    required this.conditionId,
  });

  final DateTime date;
  final double minTemperature;
  final double maxTemperature;
  final String iconCode;
  final String description;
  final int conditionId;
}

class ForecastModel {
  const ForecastModel({required this.hourly, required this.daily});
  final List<HourlyForecastModel> hourly;
  final List<DailyForecastModel> daily;
}
