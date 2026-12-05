/// The weather right now in one city.
///
/// The API answers with a `current` object that holds the numbers we show:
/// `temperature_2m` and `wind_speed_10m`. Both can arrive as an int (23) or a
/// double (22.4), so we read them as `num` and convert with `toDouble()`.
class Weather {
  const Weather({required this.temperature, required this.windSpeed});

  factory Weather.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> current =
        (json['current'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    return Weather(
      temperature: (current['temperature_2m'] as num).toDouble(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
    );
  }

  /// Temperature in degrees Celsius.
  final double temperature;

  /// Wind speed in km/h.
  final double windSpeed;
}
