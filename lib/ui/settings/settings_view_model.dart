import 'package:flutter/foundation.dart';

import '../../data/sensor_repository.dart';

class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel(this._repository) {
    _repository.addListener(notifyListeners);
  }

  final SensorRepository _repository;

  bool get fahrenheit => _repository.fahrenheit;

  Future<void> setFahrenheit(bool value) => _repository.setFahrenheit(value);

  Future<void> deleteReadings() => _repository.deleteReadings();

  @override
  void dispose() {
    _repository.removeListener(notifyListeners);
    super.dispose();
  }
}
