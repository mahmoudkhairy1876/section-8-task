import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/city.dart';
import '../models/weather.dart';
import '../providers/city_provider.dart';
import '../providers/weather_providers.dart';

/// The only screen: pick a city, watch its live weather.
///
/// No setState and no FutureBuilder here. Riverpod holds the state, and
/// [weatherProvider] reloads by itself when the city changes.
class WeatherScreen extends ConsumerWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final City city = ref.watch(selectedCityProvider);
    final AsyncValue<Weather> weatherAsync = ref.watch(weatherProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Weather'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: <Widget>[
          IconButton(
            tooltip: 'Refresh',
            onPressed: () => ref.invalidate(weatherProvider),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            CitySelector(
              selectedCity: city,
              onSelected: (City newCity) =>
                  ref.read(selectedCityProvider.notifier).selectCity(newCity),
            ),
            const Divider(height: 1),
            Expanded(
              child: weatherAsync.when(
                loading: () => LoadingView(cityName: city.name),
                error: (Object error, StackTrace stackTrace) => ErrorView(
                  message: weatherErrorMessage(error),
                  onRetry: () => ref.invalidate(weatherProvider),
                ),
                data: (Weather weather) => WeatherView(
                  cityName: city.name,
                  weather: weather,
                  onRefresh: () => ref.invalidate(weatherProvider),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A row of city chips. Pressing one calls the notifier, nothing else.
class CitySelector extends StatelessWidget {
  const CitySelector({
    required this.selectedCity,
    required this.onSelected,
    super.key,
  });

  final City selectedCity;
  final ValueChanged<City> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: <Widget>[
          for (final City city in cities)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(city.name),
                selected: city.name == selectedCity.name,
                onSelected: (_) => onSelected(city),
              ),
            ),
        ],
      ),
    );
  }
}

class LoadingView extends StatelessWidget {
  const LoadingView({required this.cityName, super.key});

  final String cityName;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            'Loading the weather for $cityName...',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

class WeatherView extends StatelessWidget {
  const WeatherView({
    required this.cityName,
    required this.weather,
    required this.onRefresh,
    super.key,
  });

  final String cityName;
  final Weather weather;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              iconForTemperature(weather.temperature),
              size: 96,
              color: colorForTemperature(weather.temperature),
            ),
            const SizedBox(height: 16),
            Text(cityName, style: theme.textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(
              '${weather.temperature.toStringAsFixed(1)} \u00B0C',
              style: theme.textTheme.displayMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Wind ${weather.windSpeed.toStringAsFixed(1)} km/h',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              describeTemperature(weather.temperature),
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh'),
            ),
          ],
        ),
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView({required this.message, required this.onRetry, super.key});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.cloud_off, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red, fontSize: 16),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}

IconData iconForTemperature(double temperature) {
  if (temperature >= 30) {
    return Icons.wb_sunny;
  }
  if (temperature >= 20) {
    return Icons.wb_cloudy;
  }
  return Icons.ac_unit;
}

Color colorForTemperature(double temperature) {
  if (temperature >= 30) {
    return Colors.deepOrange;
  }
  if (temperature >= 20) {
    return Colors.lightBlue;
  }
  return Colors.blueGrey;
}

String describeTemperature(double temperature) {
  if (temperature >= 30) {
    return 'Hot';
  }
  if (temperature >= 20) {
    return 'Mild';
  }
  return 'Cold';
}
