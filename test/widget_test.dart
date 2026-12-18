import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_project/main.dart';
import 'package:my_project/screens/dashboard.dart';
import 'package:my_project/screens/login_screen.dart';
import 'package:my_project/screens/registration_screen.dart';
import 'package:my_project/screens/user_profile_screen.dart';
import 'package:my_project/widgets/room_card.dart';

Future<void> press(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

Future<void> checkFlow(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(const RoomSenseApp());
  expect(find.byType(LoginScreen), findsOneWidget);
  expect(find.byType(TextField), findsNWidgets(2));

  await press(tester, find.text('Створити обліковий запис'));
  expect(find.byType(RegistrationScreen), findsOneWidget);
  expect(find.byType(TextField), findsNWidgets(3));
  await press(tester, find.text('Зареєструватися'));
  expect(find.byType(LoginScreen), findsOneWidget);

  await press(tester, find.text('Увійти'));
  expect(find.byType(Dashboard), findsOneWidget);
  final cards = find.byType(RoomCard);
  expect(cards, findsNWidgets(4));
  expect(find.text('22,4 °C'), findsOneWidget);
  expect(find.text('Вологість 48 %'), findsOneWidget);
  final first = tester.getTopLeft(cards.at(0));
  final second = tester.getTopLeft(cards.at(1));
  if (size.width < 680) {
    expect(second.dx, first.dx);
    expect(second.dy, greaterThan(first.dy));
  } else {
    expect(second.dy, first.dy);
    expect(second.dx, greaterThan(first.dx));
  }

  await press(tester, find.byIcon(Icons.account_circle_outlined));
  expect(find.byType(UserProfileScreen), findsOneWidget);
  expect(find.text('andrii@example.com'), findsOneWidget);
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
  expect(find.byType(Dashboard), findsOneWidget);
  await press(tester, find.byIcon(Icons.account_circle_outlined));
  await press(tester, find.text('Вийти'));
  expect(find.byType(LoginScreen), findsOneWidget);
}

void main() {
  for (final size in const [
    Size(375, 667),
    Size(412, 915),
    Size(800, 1280),
    Size(1024, 768),
  ]) {
    testWidgets('Навігація і картки: $size', (tester) async {
      await checkFlow(tester, size);
    });
  }
}
