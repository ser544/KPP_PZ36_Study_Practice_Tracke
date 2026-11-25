import 'package:flutter_test/flutter_test.dart';
import 'package:practice_tracker/core/validation/validators.dart';

void main() {
  group('Validators', () {
    test('requiredText checks emptiness and length', () {
      final validate = Validators.requiredText('Вкажіть назву.', maxLength: 5);

      expect(validate(''), 'Вкажіть назву.');
      expect(validate('   '), 'Вкажіть назву.');
      expect(validate('abcdef'), 'Максимум 5 символів');
      expect(validate('abc'), isNull);
    });

    test('optionalText only checks the length', () {
      final validate = Validators.optionalText(maxLength: 5);

      expect(validate(''), isNull);
      expect(validate(null), isNull);
      expect(validate('abcdef'), 'Максимум 5 символів');
    });

    test('requiredDate checks emptiness and format', () {
      final validate = Validators.requiredDate('Оберіть дату.');

      expect(validate(''), 'Оберіть дату.');
      expect(validate('31.02.2026'), isNotNull);
      expect(validate('06.10.2026'), isNull);
    });

    test('dateWithin keeps the date inside the practice period', () {
      final validate = Validators.dateWithin(
        DateTime(2026, 9, 21),
        DateTime(2026, 10, 30),
        emptyMessage: 'Оберіть дату.',
      );

      expect(validate(''), 'Оберіть дату.');
      expect(validate('20.09.2026'), 'Дата має бути в межах періоду практики.');
      expect(validate('31.10.2026'), 'Дата має бути в межах періоду практики.');
      expect(validate('21.09.2026'), isNull);
      expect(validate('30.10.2026'), isNull);
    });

    test('hours accepts a number from 0 (exclusive) to 24', () {
      expect(Validators.hours(''), 'Вкажіть кількість годин.');
      expect(Validators.hours('abc'), 'Введіть число, більше за 0.');
      expect(Validators.hours('0'), 'Введіть число, більше за 0.');
      expect(Validators.hours('-2'), 'Введіть число, більше за 0.');
      expect(Validators.hours('25'), 'Не більше 24 годин за добу.');
      expect(Validators.hours('1,5'), isNull);
      expect(Validators.hours('24'), isNull);
    });

    test('endDateNotBeforeStart compares with the start date', () {
      final validate = Validators.endDateNotBeforeStart(
        () => '10.10.2026',
        emptyMessage: 'Оберіть дату завершення.',
      );

      expect(validate(''), 'Оберіть дату завершення.');
      expect(
        validate('01.10.2026'),
        'Дата завершення не може бути раніше за дату початку.',
      );
      expect(validate('10.10.2026'), isNull);
      expect(validate('20.10.2026'), isNull);
    });
  });
}
