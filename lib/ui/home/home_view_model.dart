import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../data/sensor_repository.dart';
import '../../domain/models.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel(this._repository) {
    _repository.addListener(_onRepositoryChanged);
    _lifecycle = AppLifecycleListener(
      onShow: _repository.start,
      onHide: _repository.stop,
    );
    unawaited(_repository.start());
    unawaited(_loadRecent());
  }

  final SensorRepository _repository;
  late final AppLifecycleListener _lifecycle;
  int _tab = 0;
  String? _selectedId;
  List<Reading> _recent = const [];
  String? _loadedId;
  int _loadedVersion = -1;

  int get tab => _tab;
  List<Sensor> get sensors => _repository.sensors;
  Sensor? get selected =>
      _repository.sensor(_selectedId ?? '') ??
      (sensors.isEmpty ? null : sensors.first);
  List<Reading> get recent => _recent;
  bool get listening => _repository.listening;
  ScanProblem? get problem => _repository.problem;
  bool get fahrenheit => _repository.fahrenheit;

  bool get problemOpensSettings =>
      (problem?.opensSettings ?? false) && _repository.canOpenSettings;

  int get liveCount => _repository.liveSensorCount;
  int get nearbyCount => _repository.otherDeviceCount;

  String nameOf(Sensor sensor) => _repository.nameOf(sensor);

  void selectTab(int tab) {
    _tab = tab;
    notifyListeners();
  }

  void select(String id) {
    _selectedId = id;
    _onRepositoryChanged();
  }

  Future<void> fixProblem() =>
      problemOpensSettings ? _repository.openSettings() : _repository.start();

  void _onRepositoryChanged() {
    if (selected?.id != _loadedId ||
        _repository.readingsVersion != _loadedVersion) {
      unawaited(_loadRecent());
    }
    notifyListeners();
  }

  Future<void> _loadRecent() async {
    final id = _loadedId = selected?.id;
    _loadedVersion = _repository.readingsVersion;
    _recent = id == null
        ? const []
        : await _repository.readings(id, const Duration(hours: 3));
    notifyListeners();
  }

  @override
  void dispose() {
    _repository.removeListener(_onRepositoryChanged);
    _lifecycle.dispose();
    super.dispose();
  }
}
