import 'package:dio/dio.dart';

import '../models/weather.dart';

/// Talks to the Open-Meteo API. It never touches the network on its own: the
/// [Dio] instance is injected from the provider so there is one client for the
/// whole app.
class WeatherRepo {
  WeatherRepo(this._dio);

  final Dio _dio;

  Future<Weather> getWeather(double latitude, double longitude) async {
    final Response<Map<String, dynamic>> response =
        await _dio.get<Map<String, dynamic>>(
      '/v1/forecast',
      queryParameters: <String, dynamic>{
        'latitude': latitude,
        'longitude': longitude,
        'current': 'temperature_2m,wind_speed_10m',
      },
    );

    final Map<String, dynamic>? data = response.data;
    if (data == null) {
      throw const FormatException('The weather server sent an empty answer.');
    }
    return Weather.fromJson(data);
  }
}
