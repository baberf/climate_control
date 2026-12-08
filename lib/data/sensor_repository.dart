import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/models.dart';
import 'bluetooth_service.dart';
import 'database_service.dart';

class SensorRepository extends ChangeNotifier {
  SensorRepository(this._bluetooth, this._database, this._settings) {
    _subscriptions = [
      _bluetooth.adverts.listen(_onAdvert),
      _bluetooth.poweredOn.listen(_onPower),
    ];
    _timer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => notifyListeners(),
    );
  }

  final BluetoothService _bluetooth;
  final DatabaseService _database;
  final Map<String, String> _settings;
  final _sensors = <String, Sensor>{};
  final _others = <String, DateTime>{};
  final _savedMinutes = <String, int>{};
  late final List<StreamSubscription<Object>> _subscriptions;
  late final Timer _timer;
  bool _starting = false;
  bool _listening = false;
  ScanProblem? _problem;
  int _readingsVersion = 0;

  bool get listening => _listening;
  ScanProblem? get problem => _problem;
  bool get canOpenSettings => _bluetooth.canOpenSettings;
  int get readingsVersion => _readingsVersion;

  List<Sensor> get sensors =>
      _sensors.values.toList()
        ..sort((a, b) => a.firstSeen.compareTo(b.firstSeen));

  Sensor? sensor(String id) => _sensors[id];

  int get liveSensorCount => _sensors.values.where((s) => s.isLive).length;

  int get otherDeviceCount {
    final now = DateTime.now();
    _others.removeWhere((_, seen) => now.difference(seen).inSeconds > 60);
    return _others.length;
  }

  bool get fahrenheit =>
      (_settings['fahrenheit'] ??
          '${PlatformDispatcher.instance.locale.countryCode == 'US'}') ==
      'true';

  Future<void> setFahrenheit(bool value) =>
      _saveSetting('fahrenheit', '$value');

  String nameOf(Sensor s) => _settings['name:${s.id}'] ?? 'Sensor ${s.shortId}';

  Future<void> rename(Sensor s, String name) => _saveSetting(
    'name:${s.id}',
    name.trim().isEmpty ? 'Sensor ${s.shortId}' : name.trim(),
  );

  Future<List<Reading>> readings(String sensorId, Duration window) =>
      _database.readings(sensorId, window);

  Future<void> deleteReadings() async {
    await _database.deleteReadings();
    _readingsVersion++;
    notifyListeners();
  }

  Future<void> start() async {
    if (_starting || _listening) return;
    _starting = true;
    _problem = await _bluetooth.start();
    _listening = _problem == null;
    _starting = false;
    notifyListeners();
  }

  Future<void> stop() async {
    _listening = false;
    await _bluetooth.stop();
  }

  Future<void> openSettings() => _bluetooth.openSettings();

  Future<void> _saveSetting(String key, String value) async {
    _settings[key] = value;
    notifyListeners();
    await _database.saveSetting(key, value);
  }

  void _onPower(bool on) {
    if (on) {
      unawaited(start());
    } else {
      _listening = false;
      _problem = ScanProblem.bluetoothOff;
      notifyListeners();
    }
  }

  Future<void> _onAdvert(Advert advert) async {
    final record = advert.record;
    if (record == null) {
      if (!_sensors.containsKey(advert.id)) _others[advert.id] = DateTime.now();
      return;
    }
    _others.remove(advert.id);
    _sensors
        .putIfAbsent(advert.id, () => Sensor(advert.id))
        .update(
          record: record,
          name: advert.name,
          rssi: advert.rssi,
          connectable: advert.connectable,
        );
    notifyListeners();
    final minute = DateTime.now().millisecondsSinceEpoch ~/ 60000;
    if (_savedMinutes[advert.id] == minute) return;
    _savedMinutes[advert.id] = minute;
    await _database.saveReading(advert.id, record);
    _readingsVersion++;
    notifyListeners();
  }

  @override
  void dispose() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    _timer.cancel();
    super.dispose();
  }
}
