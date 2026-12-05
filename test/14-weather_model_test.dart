import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/models/weather.dart';

void main() {
  test('Weather.fromJson reads the values inside current', () {
    final Weather weather = Weather.fromJson(<String, dynamic>{
      'latitude': 30.0,
      'longitude': 31.25,
      'current': <String, dynamic>{
        'time': '2026-12-02T14:00',
        'temperature_2m': 22.4,
        'wind_speed_10m': 11.2,
      },
    });

    expect(weather.temperature, 22.4);
    expect(weather.windSpeed, 11.2);
  });

  test('Weather.fromJson turns whole numbers into doubles', () {
    final Weather weather = Weather.fromJson(<String, dynamic>{
      'current': <String, dynamic>{
        'temperature_2m': 23,
        'wind_speed_10m': 10,
      },
    });

    expect(weather.temperature, 23.0);
    expect(weather.windSpeed, 10.0);
  });
}
