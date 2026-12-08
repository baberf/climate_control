import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/sensor_repository.dart';
import '../../domain/models.dart';

class HistoryViewModel extends ChangeNotifier {
  HistoryViewModel(this._repository, this.sensor) {
    _repository.addListener(_onRepositoryChanged);
    unawaited(_load());
  }

  static const windows = {
    '1 h': Duration(hours: 1),
    '24 h': Duration(hours: 24),
    '7 days': Duration(days: 7),
  };

  final SensorRepository _repository;
  final Sensor? sensor;
  bool _humidity = false;
  Duration _window = const Duration(hours: 24);
  List<Reading> _readings = const [];
  int _loadedVersion = -1;

  bool get humidity => _humidity;
  Duration get window => _window;
  List<Reading> get readings => _readings;
  bool get fahrenheit => _repository.fahrenheit;
  String? get name => sensor == null ? null : _repository.nameOf(sensor!);

  void showHumidity(bool value) {
    _humidity = value;
    notifyListeners();
  }

  void selectWindow(Duration window) {
    _window = window;
    unawaited(_load());
  }

  void _onRepositoryChanged() {
    if (_repository.readingsVersion != _loadedVersion) unawaited(_load());
    notifyListeners();
  }

  Future<void> _load() async {
    _loadedVersion = _repository.readingsVersion;
    final s = sensor;
    _readings = s == null
        ? const []
        : await _repository.readings(s.id, _window);
    notifyListeners();
  }

  @override
  void dispose() {
    _repository.removeListener(_onRepositoryChanged);
    super.dispose();
  }
}
