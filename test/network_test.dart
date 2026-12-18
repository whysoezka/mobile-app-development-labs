import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/models.dart';
import 'package:my_project/domain/session.dart';
import 'package:my_project/ui/app.dart';

import 'fakes.dart';

void main() {
  testWidgets('Вхід без мережі та повторна спроба після відновлення', (
    t,
  ) async {
    final link = DemoNetwork()..online = false;
    final store = MemorySession();
    const email = 'room3@example.com';
    final auth = DemoAuth()..user = const Profile(1, 'Andrii', email);
    await t.pumpWidget(
      RoomSenseApp(
        session: Session(auth, store, link),
        rooms: DemoRooms(),
        sensor: DemoSensor(),
      ),
    );
    await t.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await t.enterText(fields.first, email);
    await t.enterText(fields.last, 'Room2026');
    await t.tap(find.text('Увійти'));
    await t.pumpAndSettle();
    expect(find.text('Для входу потрібен інтернет.'), findsOneWidget);
    expect(store.id, isNull);
    expect(find.byType(AlertDialog), findsOneWidget);
    await t.tap(find.text('Зрозуміло'));
    await t.pumpAndSettle();
    link.online = true;
    link.changes.add(true);
    await t.pumpAndSettle();
    await t.tap(find.text('Увійти'));
    await t.pumpAndSettle();
    expect(find.text('Моя оселя'), findsOneWidget);
    expect(store.id, 1);
    await t.tap(find.byIcon(Icons.account_circle_outlined));
    await t.pumpAndSettle();
    link.changes.add(false);
    await t.pumpAndSettle();
    expect(find.text('Andrii'), findsOneWidget);
    expect(find.textContaining('Немає інтернету'), findsOneWidget);
    await t.tap(find.text('Вийти'));
    await t.pumpAndSettle();
    await t.tap(find.text('Скасувати'));
    await t.pumpAndSettle();
    expect(store.id, 1);
    await t.tap(find.text('Вийти'));
    await t.pumpAndSettle();
    await t.tap(find.text('Так, вийти'));
    await t.pumpAndSettle();
    expect(store.id, isNull);
    expect(find.text('Увійти'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pumpAndSettle();
    await link.changes.close();
  });
}
