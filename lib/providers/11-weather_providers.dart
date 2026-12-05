import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/city.dart';
import '../models/weather.dart';
import '../repo/weather_repo.dart';
import 'city_provider.dart';

/// One Dio client for the whole app: base URL and timeouts live here, not
/// inside single requests.
final Provider<Dio> dioProvider = Provider<Dio>((Ref ref) {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.open-meteo.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      responseType: ResponseType.json,
    ),
  );
  ref.onDispose(dio.close);
  return dio;
});

final Provider<WeatherRepo> weatherRepoProvider = Provider<WeatherRepo>((Ref ref) {
  return WeatherRepo(ref.watch(dioProvider));
});

/// Watches [selectedCityProvider], so picking another city reloads the weather
/// automatically. We never call the API from the UI.
final FutureProvider<Weather> weatherProvider = FutureProvider<Weather>((Ref ref) {
  final City city = ref.watch(selectedCityProvider);
  final WeatherRepo repo = ref.watch(weatherRepoProvider);
  return repo.getWeather(city.latitude, city.longitude);
});

/// Turns a failure into a sentence the user can act on.
String weatherErrorMessage(Object error) {
  if (error is DioException) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return 'The weather server took too long to answer. Check your internet and try again.';
      case DioExceptionType.connectionError:
        return 'No internet connection. Turn your internet back on and press Try again.';
      case DioExceptionType.badResponse:
        final int? status = error.response?.statusCode;
        return 'The weather server answered with an error${status == null ? '' : ' ($status)'}. Try again in a moment.';
      case DioExceptionType.cancel:
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        break;
    }
  }
  return 'Something went wrong while loading the weather. Press Try again.';
}
