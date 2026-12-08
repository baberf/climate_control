import 'package:climate_control/ui/core/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatTemp', () {
    expect(formatTemp(21.46, fahrenheit: false), '21.5');
    expect(formatTemp(20, fahrenheit: true), '68.0');
    expect(formatTemp(-40, fahrenheit: true), '-40.0');
  });
}
