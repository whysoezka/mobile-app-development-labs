import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/session.dart';
import 'package:my_project/ui/app.dart';

import 'fakes.dart';

Future<void> flow(WidgetTester t, Size size) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = size;
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
  Future<void> press(Finder finder) async {
    await t.ensureVisible(finder);
    await t.pumpAndSettle();
    await t.tap(finder);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  }

  Future<void> field(int i, String text) async {
    await t.enterText(find.byType(TextFormField).at(i), text);
    await t.pumpAndSettle();
  }

  await t.pumpWidget(
    RoomSenseApp(
      session: Session(DemoAuth(), MemorySession(), DemoNetwork()),
      rooms: DemoRooms(),
      sensor: DemoSensor(),
    ),
  );
  await t.pumpAndSettle();
  await press(find.text('Створити обліковий запис'));
  await field(0, 'Test2');
  await field(1, 'room3');
  await field(2, '123');
  await press(find.text('Зареєструватися'));
  expect(find.textContaining('8 символів'), findsOneWidget);
  await field(0, 'Андрій');
  await field(1, 'room3@example.com');
  await field(2, 'Room2026');
  await press(find.text('Зареєструватися'));
  expect(find.textContaining('запис створено'), findsOneWidget);
  await field(1, 'Room2027');
  await press(find.text('Увійти'));
  expect(find.text('Неправильна пошта або пароль.'), findsOneWidget);
  await field(1, 'Room2026');
  await press(find.text('Увійти'));
  await press(find.text('Додати кімнату'));
  await field(0, 'Вітальня');
  await field(1, '22,4');
  await field(2, '101');
  await press(find.text('Зберегти'));
  expect(find.textContaining('0 до 100'), findsOneWidget);
  await field(2, '48');
  await press(find.text('Зберегти'));
  expect(find.text('22,4 °C'), findsOneWidget);
  await press(find.byIcon(Icons.edit_outlined));
  await field(1, '24');
  await field(2, '55');
  await press(find.text('Зберегти'));
  expect(find.text('Вологість 55 %'), findsOneWidget);
  await press(find.byIcon(Icons.delete_outline));
  await press(find.text('Скасувати'));
  expect(find.text('Вітальня'), findsOneWidget);
  await press(find.byIcon(Icons.account_circle_outlined));
  expect(find.text('Андрій'), findsOneWidget);
  await t.binding.handlePopRoute();
  await t.pumpAndSettle();
  await press(find.byIcon(Icons.delete_outline));
  await press(find.text('Видалити'));
  expect(find.text('Вітальня'), findsNothing);
  await press(find.byIcon(Icons.account_circle_outlined));
  await press(find.text('Вийти'));
  await press(find.text('Скасувати'));
  await press(find.text('Вийти'));
  await press(find.text('Так, вийти'));
  expect(find.text('Увійти'), findsOneWidget);
}

void main() {
  testWidgets('Телефон 375 × 667', (t) => flow(t, const Size(375, 667)));
  testWidgets('Планшет 1024 × 768', (t) => flow(t, const Size(1024, 768)));
}
