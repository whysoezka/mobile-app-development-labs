import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_project/main.dart';

Future<void> submit(WidgetTester tester, String value) async {
  await tester.enterText(find.byType(TextField), value);
  final button = find.byType(FilledButton);
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void expectCount(WidgetTester tester, int value) {
  final label = tester.widget<Text>(find.byKey(const Key('count')));
  expect(label.data, '$value');
}

void main() {
  testWidgets('Старт із нуля і додавання чисел зі знаком', (tester) async {
    await tester.pumpWidget(const CounterApp());
    expectCount(tester, 0);
    await submit(tester, '7');
    expectCount(tester, 7);
    await submit(tester, '-2');
    expectCount(tester, 5);
    await submit(tester, '+4');
    expectCount(tester, 9);
    await submit(tester, '-10');
    expectCount(tester, -1);
  });

  testWidgets('Невалідні рядки не змінюють суму', (tester) async {
    await tester.pumpWidget(const CounterApp());
    await submit(tester, '5');
    for (final text in [
      '3.5',
      '3,5',
      'abc',
      '#!',
      '',
      '0x10',
      ' 3',
      'avada kedavra',
      'Avada Kedavra ',
      'Avada  Kedavra',
      '9999999999999999999999999',
    ]) {
      await submit(tester, text);
      expectCount(tester, 5);
      expect(find.textContaining('точну команду'), findsOneWidget);
    }
    await submit(tester, 'Avada Kedavra');
    expectCount(tester, 0);
    expect(find.textContaining('точну команду'), findsNothing);
  });

  testWidgets('Кнопка Done виконує дію один раз', (tester) async {
    await tester.pumpWidget(const CounterApp());
    await tester.enterText(find.byType(TextField), '8');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expectCount(tester, 8);
    await submit(tester, 'Avada Kedavra');
    expectCount(tester, 0);
  });

  testWidgets('Переповнення int на мобільному пристрої', (tester) async {
    await tester.pumpWidget(const CounterApp());
    await submit(tester, '9223372036854775807');
    await submit(tester, '1');
    expectCount(tester, 9223372036854775807);
    expect(find.textContaining('за межами'), findsOneWidget);
  });
}
