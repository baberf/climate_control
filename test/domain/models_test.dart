import 'package:climate_control/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';

GoveeRecord record({double tempC = 20, double humidity = 50}) =>
    GoveeRecord(bytes: const [], packed: 0, tempC: tempC, humidity: humidity);

void main() {
  group('GoveeRecord', () {
    test('dewPointC', () {
      expect(record(tempC: 20, humidity: 50).dewPointC, closeTo(9.3, 0.1));
    });

    test('humidityFeel', () {
      expect(record(humidity: 29.9).humidityFeel, 'Dry air');
      expect(record(humidity: 30).humidityFeel, 'Comfortable humidity');
      expect(record(humidity: 60).humidityFeel, 'Comfortable humidity');
      expect(record(humidity: 60.1).humidityFeel, 'Slightly humid');
      expect(record(humidity: 70).humidityFeel, 'Slightly humid');
      expect(record(humidity: 70.1).humidityFeel, startsWith('Humid'));
    });
  });

  group('Sensor', () {
    bool liveAfter(Sensor sensor, int seconds) {
      sensor.lastSeen = DateTime.now().subtract(Duration(seconds: seconds));
      return sensor.isLive;
    }

    test('isLive waits 90 seconds before any gaps are known', () {
      final sensor = Sensor('id');

      expect(liveAfter(sensor, 89), isTrue);
      expect(liveAfter(sensor, 91), isFalse);
    });

    test('isLive waits twice the longest recent gap, at least 15 seconds', () {
      final sensor = Sensor('id')..gapsMs.addAll([2000, 3000]);

      expect(liveAfter(sensor, 14), isTrue);
      expect(liveAfter(sensor, 16), isFalse);

      sensor.gapsMs.add(30000);
      expect(liveAfter(sensor, 59), isTrue);
      expect(liveAfter(sensor, 61), isFalse);
    });

    test('update smooths the signal strength', () {
      final sensor = Sensor('id')
        ..update(record: record(), rssi: -60)
        ..update(record: record(), rssi: -80);

      expect(sensor.rssi, -80);
      expect(sensor.smoothRssi, closeTo(-66, 0.001));
    });

    test('update keeps the last 60 signal readings and 50 gaps', () {
      final sensor = Sensor('id');
      for (var i = 0; i < 100; i++) {
        sensor.update(record: record(), rssi: -i);
      }

      expect(sensor.packets, 100);
      expect(sensor.rssiHistory, hasLength(60));
      expect(sensor.rssiHistory.last, -99);
      expect(sensor.gapsMs, hasLength(50));
    });
  });
}
