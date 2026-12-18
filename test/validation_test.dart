import 'package:flutter_test/flutter_test.dart';
import 'package:my_project/domain/models.dart';
import 'package:my_project/domain/validation.dart';

void main() {
  test('Ім’я з апострофом, цифри й порожні рядки', () {
    expect(Validation.name('Мар’ян'), isNull);
    expect(Validation.name('Андрій2'), isNotNull);
    expect(Validation.name('  '), isNotNull);
  });
  test('Адреса має містити локальну частину і домен', () {
    expect(Validation.email('room3@example.com'), isNull);
    for (final value in ['a@b', 'bad', 'a@@b.ua', 'a..a@b.ua', 'a b@b.ua']) {
      expect(Validation.email(value), isNotNull);
    }
  });
  test('Мінімальна довжина пароля та обмеження bcrypt', () {
    expect(Validation.password('Room2026'), isNull);
    expect(Validation.password('1234567'), isNotNull);
    expect(Validation.password('        '), isNotNull);
    expect(Validation.password('я' * 37), isNotNull);
  });
  test('Температура з комою і граничні значення', () {
    expect(Validation.number('22,4'), 22.4);
    expect(Validation.temperature('-50'), isNull);
    expect(Validation.temperature('80'), isNull);
    for (final value in ['-51', '81', 'NaN', 'Infinity', 'abc']) {
      expect(Validation.temperature(value), isNotNull);
    }
  });
  test('Ціла вологість від 0 до 100', () {
    expect(Validation.humidity('0'), isNull);
    expect(Validation.humidity('100'), isNull);
    for (final value in ['-1', '101', '3.5', '']) {
      expect(Validation.humidity(value), isNotNull);
    }
  });
  test('Перевірка перед записом даних', () {
    expect(
      () => Validation.checkRoom(const Room(' ', 22, 45)),
      throwsA(isA<UserError>()),
    );
    expect(
      () => Validation.checkAccount('test', '123'),
      throwsA(isA<UserError>()),
    );
  });
}
