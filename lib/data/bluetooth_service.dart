import 'dart:io';

import 'package:flutter/services.dart';
import 'package:universal_ble/universal_ble.dart';

import '../domain/models.dart';

class Advert {
  const Advert({
    required this.id,
    this.name,
    this.rssi,
    this.connectable,
    this.record,
  });

  final String id;
  final String? name;
  final int? rssi;
  final bool? connectable;
  final GoveeRecord? record;
}

class BluetoothService {
  static const _location = MethodChannel('climate_control/location');

  bool get canOpenSettings => Platform.isAndroid;

  Stream<Advert> get adverts => UniversalBle.scanStream.map(
    (d) => Advert(
      id: d.deviceId,
      name: d.name,
      rssi: d.rssi,
      connectable: d.connectable,
      record: decodeGovee(d.name ?? '', {
        for (final m in d.manufacturerDataList) m.companyId: m.payload,
      }),
    ),
  );

  Stream<bool> get poweredOn => UniversalBle.availabilityStream
      .where(
        (s) =>
            s == AvailabilityState.poweredOn ||
            s == AvailabilityState.poweredOff,
      )
      .map((s) => s == AvailabilityState.poweredOn);

  Future<ScanProblem?> start() async {
    try {
      await UniversalBle.requestPermissions();
    } catch (_) {
      return ScanProblem.bluetoothDenied;
    }
    if (Platform.isAndroid) {
      final s = await _location.invokeMapMethod<String, bool>('request');
      if (s?['precise'] != true) return ScanProblem.locationDenied;
      if (s?['on'] != true) return ScanProblem.locationOff;
    }
    try {
      await UniversalBle.startScan(
        platformConfig: PlatformConfig(
          android: AndroidOptions(scanMode: AndroidScanMode.lowLatency),
        ),
      );
    } catch (_) {
      return ScanProblem.bluetoothOff;
    }
    return null;
  }

  Future<void> stop() => UniversalBle.stopScan();

  Future<void> openSettings() => _location.invokeMethod('settings');
}

final _beacon = 'INTELLI_ROCKS_HW'.codeUnits;
const _govee = [0x88, 0xEC, 0x00];
const _apple = [0x4C, 0x00, 0x02, 0x15];

int _indexOf(List<int> data, List<int> part, [int from = 0]) {
  for (var i = from; i + part.length <= data.length; i++) {
    var match = true;
    for (var j = 0; j < part.length && match; j++) {
      match = data[i + j] == part[j];
    }
    if (match) return i;
  }
  return -1;
}

GoveeRecord? decodeGovee(String name, Map<int, List<int>> data) {
  final blobs = [
    for (final e in data.entries) [e.key & 0xFF, e.key >> 8, ...e.value],
  ];
  final hasBeacon = blobs.any((b) => _indexOf(b, _beacon) >= 0);
  if (!name.contains('H5075') && (name.isNotEmpty || !hasBeacon)) return null;
  for (final b in blobs) {
    final i = _indexOf(b, _govee);
    if (i < 0 || i + 6 > b.length) continue;
    var end = i + 6;
    while (end < b.length && end < i + 8 && _indexOf(b, _apple, end) != end) {
      end++;
    }
    final packed = b[i + 3] << 16 | b[i + 4] << 8 | b[i + 5];
    final value = packed & 0x7FFFFF;
    final sign = packed & 0x800000 == 0 ? 1 : -1;
    final battery = end > i + 6 ? b[i + 6] : null;
    final tempC = value ~/ 1000 / 10 * sign;
    if (tempC.abs() > 60 || (battery ?? 0) > 100) return null;
    return GoveeRecord(
      bytes: b.sublist(i, end),
      packed: value,
      tempC: tempC,
      humidity: value % 1000 / 10,
      battery: battery,
    );
  }
  return null;
}
