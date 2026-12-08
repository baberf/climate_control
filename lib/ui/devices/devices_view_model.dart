import 'package:flutter/foundation.dart';

import '../../data/sensor_repository.dart';
import '../../domain/models.dart';

class DevicesViewModel extends ChangeNotifier {
  DevicesViewModel(this._repository) {
    _repository.addListener(notifyListeners);
  }

  final SensorRepository _repository;

  List<Sensor> get sensors => _repository.sensors;
  int get liveCount => _repository.liveSensorCount;
  int get nearbyCount => _repository.otherDeviceCount;

  String nameOf(Sensor sensor) => _repository.nameOf(sensor);

  @override
  void dispose() {
    _repository.removeListener(notifyListeners);
    super.dispose();
  }
}
