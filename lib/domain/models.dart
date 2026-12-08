import 'dart:math';

class Reading {
  const Reading(this.time, this.tempC, this.humidity);

  final DateTime time;
  final double tempC;
  final double humidity;
}

class GoveeRecord {
  const GoveeRecord({
    required this.bytes,
    required this.packed,
    required this.tempC,
    required this.humidity,
    this.battery,
  });

  final List<int> bytes;
  final int packed;
  final double tempC;
  final double humidity;
  final int? battery;

  double get dewPointC {
    final g = log(max(humidity, 1) / 100) + 17.62 * tempC / (243.12 + tempC);
    return 243.12 * g / (17.62 - g);
  }

  String get humidityFeel => switch (humidity) {
    < 30 => 'Dry air',
    <= 60 => 'Comfortable humidity',
    <= 70 => 'Slightly humid',
    _ => 'Humid, watch for condensation',
  };
}

class Sensor {
  Sensor(this.id);

  final String id;
  final DateTime firstSeen = DateTime.now();
  final List<double> rssiHistory = [];
  final List<int> gapsMs = [];
  String name = '';
  GoveeRecord? record;
  int? rssi;
  double? smoothRssi;
  bool connectable = false;
  int packets = 0;
  DateTime lastSeen = DateTime.now();

  String get shortId {
    final s = name.isNotEmpty ? name : id.replaceAll(':', '');
    return s.substring(max(0, s.length - 4));
  }

  bool get isLive {
    final longestGap = gapsMs.isEmpty ? 45000 : gapsMs.reduce(max);
    final limit = (longestGap * 2).clamp(15000, 90000);
    return DateTime.now().difference(lastSeen).inMilliseconds < limit;
  }

  double? get averageGapSeconds => gapsMs.isEmpty
      ? null
      : gapsMs.reduce((a, b) => a + b) / gapsMs.length / 1000;

  void update({
    required GoveeRecord record,
    String? name,
    int? rssi,
    bool? connectable,
  }) {
    final now = DateTime.now();
    final gap = now.difference(lastSeen).inMilliseconds;
    if (packets > 0 && gap < 90000) _add(gapsMs, gap, 50);
    packets++;
    lastSeen = now;
    this.record = record;
    this.name = name ?? this.name;
    this.connectable = connectable ?? this.connectable;
    if (rssi != null) {
      this.rssi = rssi;
      smoothRssi = smoothRssi == null
          ? rssi * 1.0
          : smoothRssi! * 0.7 + rssi * 0.3;
      _add(rssiHistory, rssi.toDouble(), 60);
    }
  }

  static void _add<T>(List<T> list, T value, int limit) {
    list.add(value);
    if (list.length > limit) list.removeAt(0);
  }
}

enum ScanProblem {
  bluetoothOff('Bluetooth is off or unavailable.'),
  bluetoothDenied(
    'Bluetooth access is off for Climate Control. Turn it on in Settings.',
    opensSettings: true,
  ),
  locationDenied(
    'Android only shows these thermometers to apps with precise location, '
    'because they also broadcast as location beacons. Allow Location, with '
    'Precise on.',
    opensSettings: true,
  ),
  locationOff(
    'Location is off. Android hides Bluetooth sensors from apps while it is '
    'off.',
    opensSettings: true,
  );

  const ScanProblem(this.message, {this.opensSettings = false});

  final String message;
  final bool opensSettings;
}
