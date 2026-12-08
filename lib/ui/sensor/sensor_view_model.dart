import 'package:flutter/foundation.dart';

import '../../data/sensor_repository.dart';
import '../../domain/models.dart';

class SensorViewModel extends ChangeNotifier {
  SensorViewModel(this._repository, this.sensorId) {
    _repository.addListener(notifyListeners);
  }

  static const _bands = [
    'Far away',
    'In range',
    'Getting closer',
    'Close',
    'Very close',
    'Right next to it',
  ];

  final SensorRepository _repository;
  final String sensorId;

  Sensor get sensor => _repository.sensor(sensorId)!;
  String get name => _repository.nameOf(sensor);
  bool get fahrenheit => _repository.fahrenheit;

  double get findLevel => sensor.isLive
      ? (((sensor.smoothRssi ?? -95) + 95) / 50).clamp(0.0, 1.0)
      : 0;

  String get findLabel =>
      sensor.isLive ? _bands[(findLevel * 5).round()] : 'Lost the signal';

  Future<void> rename(String name) => _repository.rename(sensor, name);

  @override
  void dispose() {
    _repository.removeListener(notifyListeners);
    super.dispose();
  }
}
