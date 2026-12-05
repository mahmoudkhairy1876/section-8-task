# Section 8 – Live Weather App (Riverpod + Dio)

A small Flutter app that shows the **live** weather of a city using the free
Open-Meteo API. The fake `WeatherRepo` from the section (2 second wait, always
23°) is replaced with a real `Dio` request, and the whole UI is driven by
Riverpod. There is **no `setState` and no `FutureBuilder`** anywhere in the app.

## What it does

- Loads the current temperature and wind speed of **Cairo** on start.
- **Loading state:** a `CircularProgressIndicator` with "Loading the weather for Cairo...".
- **Data state:** the city name, the temperature in °C, the wind speed in km/h,
  and an icon that changes with the temperature (sunny / cloudy / snowflake).
- **Error state:** a red message with a **Try again** button.
- **City selector:** chips for Cairo, Amman, Riyadh, Dubai and London. Picking a
  city only calls `selectCity()`; `weatherProvider` watches the selected city,
  so Riverpod reloads the weather by itself. The UI never calls the API.
- **Refresh** button in the app bar and on the data view: `ref.invalidate(weatherProvider)`.

## API

```
https://api.open-meteo.com/v1/forecast?latitude=30.04&longitude=31.24&current=temperature_2m,wind_speed_10m
```

The values we show live inside the `current` object:

```json
{
  "current": {
    "time": "2026-12-02T14:00",
    "temperature_2m": 22.4,
    "wind_speed_10m": 11.2
  }
}
```

## Project structure

```
lib/
  main.dart                        ProviderScope + MaterialApp
  models/
    weather.dart                   Weather model + Weather.fromJson
    city.dart                      City model + the five cities
  repo/
    weather_repo.dart              WeatherRepo(Dio) + getWeather(lat, lon)
  providers/
    city_provider.dart             CityNotifier (Notifier<City>) + selectedCityProvider
    weather_providers.dart         dioProvider, weatherRepoProvider,
                                   weatherProvider (FutureProvider<Weather>),
                                   weatherErrorMessage()
  screens/
    weather_screen.dart            WeatherScreen (ConsumerWidget) + the three views
test/
  weather_model_test.dart          Weather.fromJson unit tests
```

## Providers

| Provider | Type | Job |
| --- | --- | --- |
| `dioProvider` | `Provider<Dio>` | One Dio client for the whole app (base URL, timeouts) |
| `weatherRepoProvider` | `Provider<WeatherRepo>` | Builds the repo with `ref.watch(dioProvider)` |
| `weatherProvider` | `FutureProvider<Weather>` | Watches `selectedCityProvider` and loads that city's weather |
| `selectedCityProvider` | `NotifierProvider<CityNotifier, City>` | Holds the picked city, starts on Cairo |

## How to run

```bash
flutter pub get
flutter run
```

Checked with Flutter 3.50.2 / Dart 3.14.2: `flutter analyze` reports no errors,
`flutter test` passes, and the app was run against the real API. The `sdk`
constraint is `>=3.9.0 <4.0.0`, so an older Flutter 3.x also works.

> If `flutter analyze` shows an info saying `package:flutter/material.dart` is
> deprecated in favour of `package:material_ui/material_ui.dart`, that is only a
> note printed by a newer Flutter. The import used here is the one from the
> course and it still works.

## Testing the error state

Turn the phone's internet (or the emulator's) off, press **Refresh**, and the
red message with **Try again** appears. Turn the internet back on and press
**Try again**: the weather loads again.

## Screenshots

| Loading state | Data state |
| --- | --- |
| ![Loading state](screenshots/loading.png) | ![Data state](screenshots/data.png) |

The two images in `screenshots/` are the app running against the real API
(Cairo: 15.1 °C, wind 3.3 km/h). Replace them with your own screenshots from the
emulator or phone if you prefer.
