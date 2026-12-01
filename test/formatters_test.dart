import 'package:flutter_test/flutter_test.dart';
import 'package:happybee/core/formatters.dart';

void main() {
  test('formatClock', () {
    expect(formatClock(125), '02:05');
    expect(formatClock(0), '00:00');
  });

  test('formatDurationLong', () {
    expect(formatDurationLong(45), '45 s');
    expect(formatDurationLong(120), '2 min');
    expect(formatDurationLong(125), '2 min 5 s');
  });

  test('formatDateTime', () {
    expect(formatDateTime(DateTime(2026, 12, 1, 9, 5)), '01/12/2026 09:05');
  });
}
