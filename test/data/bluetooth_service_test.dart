import 'package:climate_control/data/bluetooth_service.dart';
import 'package:flutter_test/flutter_test.dart';

const name = 'GVH5075_1A2B';
const govee = 0xEC88;
const apple = 0x004C;
final beacon = [0x02, 0x15, ...'INTELLI_ROCKS_HW'.codeUnits, 0, 1, 0, 2, 0xC5];

void main() {
  group('decodeGovee', () {
    test('decodes temperature, humidity and battery', () {
      final record = decodeGovee(name, {
        govee: [0x00, 0x03, 0x49, 0xA0, 87, 0x00],
      })!;

      expect(record.tempC, 21.5);
      expect(record.humidity, 45.6);
      expect(record.battery, 87);
    });

    test('decodes temperatures below zero', () {
      final record = decodeGovee(name, {
        govee: [0x00, 0x80, 0xC5, 0xA8, 87, 0x00],
      })!;

      expect(record.tempC, -5.0);
      expect(record.humidity, 60.0);
    });

    test('decodes the iOS merged record in either order', () {
      final goveeFirst = decodeGovee(name, {
        govee: [0x00, 0x03, 0x49, 0xA0, 87, 0x00, 0x4C, 0x00, ...beacon],
      })!;
      final beaconFirst = decodeGovee(name, {
        apple: [...beacon, 0x88, 0xEC, 0x00, 0x03, 0x49, 0xA0, 87, 0x00],
      })!;

      expect(goveeFirst.tempC, 21.5);
      expect(goveeFirst.battery, 87);
      expect(beaconFirst.tempC, 21.5);
      expect(beaconFirst.battery, 87);
    });

    test('leaves battery empty when the beacon follows straight on', () {
      final record = decodeGovee(name, {
        govee: [0x00, 0x03, 0x49, 0xA0, 0x4C, 0x00, ...beacon],
      })!;

      expect(record.tempC, 21.5);
      expect(record.battery, isNull);
    });

    test('accepts an unnamed sensor only when it sends the beacon', () {
      final payload = [0x00, 0x03, 0x49, 0xA0, 87, 0x00];

      expect(decodeGovee('', {govee: payload, apple: beacon}), isNotNull);
      expect(decodeGovee('', {govee: payload}), isNull);
    });

    test('ignores other devices', () {
      expect(
        decodeGovee('Pixel Buds', {
          govee: [0x00, 0x03, 0x49, 0xA0, 87, 0x00],
        }),
        isNull,
      );
    });

    test('rejects implausible values', () {
      expect(
        decodeGovee(name, {
          govee: [0x00, 0x0A, 0xB0, 0x54, 87, 0x00],
        }),
        isNull,
      );
      expect(
        decodeGovee(name, {
          govee: [0x00, 0x03, 0x49, 0xA0, 0xFF, 0x00],
        }),
        isNull,
      );
    });
  });
}
