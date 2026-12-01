import 'package:flutter_test/flutter_test.dart';
import 'package:happybee/core/brushing_zones.dart';

void main() {
  test('hay 6 zonas definidas', () {
    expect(brushingZones.length, 6);
  });

  test('120 s: cada zona dura 20 s', () {
    expect(zoneIndexFor(0, 120), 0);
    expect(zoneIndexFor(19, 120), 0);
    expect(zoneIndexFor(20, 120), 1);
    expect(zoneIndexFor(59, 120), 2);
    expect(zoneIndexFor(100, 120), 5);
    expect(zoneIndexFor(119, 120), 5);
  });

  test('nunca sale del rango', () {
    expect(zoneIndexFor(500, 120), 5);
    expect(zoneIndexFor(-5, 120), 0);
    expect(zoneIndexFor(10, 0), 0);
  });

  test('funciona con duraciones de prueba (20 s)', () {
    expect(zoneIndexFor(0, 20), 0);
    expect(zoneIndexFor(19, 20), 5);
  });
}
