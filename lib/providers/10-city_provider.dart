import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/city.dart';

/// Holds the city the user picked. Starts on Cairo.
class CityNotifier extends Notifier<City> {
  @override
  City build() => cairo;

  void selectCity(City city) {
    state = city;
  }
}

final NotifierProvider<CityNotifier, City> selectedCityProvider =
    NotifierProvider<CityNotifier, City>(CityNotifier.new);
