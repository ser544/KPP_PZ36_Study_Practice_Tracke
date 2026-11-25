import 'package:flutter_test/flutter_test.dart';
import 'package:practice_tracker/core/utils/hours.dart';

void main() {
  group('parseHours', () {
    test('accepts a comma and a dot as the decimal separator', () {
      expect(parseHours('6'), 6);
      expect(parseHours('1,5'), 1.5);
      expect(parseHours(' 2.25 '), 2.25);
    });

    test('returns null for text that is not a number', () {
      expect(parseHours(null), isNull);
      expect(parseHours(''), isNull);
      expect(parseHours('abc'), isNull);
      expect(parseHours('NaN'), isNull);
    });
  });

  test('hoursToInput formats the value for the input field', () {
    expect(hoursToInput(6), '6');
    expect(hoursToInput(1.5), '1,5');
  });
}
